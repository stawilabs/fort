package main

import (
	"context"
	"fmt"

	"connectrpc.com/connect"
	"github.com/pitabwire/frame"
	fconfig "github.com/pitabwire/frame/config"
	"github.com/pitabwire/frame/datastore"
	connectInterceptors "github.com/pitabwire/frame/security/interceptors/connect"
	"github.com/pitabwire/util"

	dnsadapter "github.com/antinvestor/stawi-email/adapters/dns"
	"github.com/antinvestor/stawi-email/adapters/dns/cloudflare"
	"github.com/antinvestor/stawi-email/adapters/dns/fake"
	appconfig "github.com/antinvestor/stawi-email/apps/control-plane/config"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/domain"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/feedback"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/identity"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/policy"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/reputation"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/scheduler"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/warmup"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/events"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/handlers"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
)

func main() {
	ctx := context.Background()

	cfg, err := fconfig.LoadWithOIDC[appconfig.Config](ctx)
	if err != nil {
		util.Log(ctx).WithError(err).Fatal("failed to load configuration")
	}

	if cfg.Name() == "" {
		cfg.ServiceName = "stawi-email-control-plane"
	}

	ctx, svc := frame.NewServiceWithContext(ctx,
		frame.WithConfig(&cfg),
		frame.WithDatastore(),
		frame.WithCacheManager(),
	)
	defer svc.Stop(ctx)
	log := util.Log(ctx)

	dbManager := svc.DatastoreManager()
	workMan := svc.WorkManager()
	evtsMan := svc.EventsManager()
	cacheMan := svc.CacheManager()

	// Handle migration
	if handleMigration(ctx, dbManager, cfg) {
		return
	}

	// Get database pool
	dbPool := dbManager.GetPool(ctx, datastore.DefaultPoolName)
	if dbPool == nil {
		log.Fatal("database pool is nil — check DATABASE_PRIMARY_URL")
	}

	// Create repositories
	domainRepo := repository.NewDomainRepository(ctx, dbPool, workMan)
	dkimRepo := repository.NewDKIMKeyRepository(ctx, dbPool, workMan)
	poolRepo := repository.NewIPPoolRepository(ctx, dbPool, workMan)
	ipRepo := repository.NewIPAddressRepository(ctx, dbPool, workMan)
	nodeRepo := repository.NewMTANodeRepository(ctx, dbPool, workMan)
	policyRepo := repository.NewPolicyRepository(ctx, dbPool, workMan)
	warmupRepo := repository.NewWarmupPlanRepository(ctx, dbPool, workMan)
	suppressionRepo := repository.NewSuppressionRepository(ctx, dbPool, workMan)
	deliveryEventRepo := repository.NewDeliveryEventRepository(ctx, dbPool, workMan)
	complaintEventRepo := repository.NewComplaintEventRepository(ctx, dbPool, workMan)
	dmarcRecordRepo := repository.NewDMARCRecordRepository(ctx, dbPool, workMan)
	reputationSnapshotRepo := repository.NewReputationSnapshotRepository(ctx, dbPool, workMan)
	policyDecisionRepo := repository.NewPolicyDecisionRepository(ctx, dbPool, workMan)

	// Create DNS adapter
	dnsAdapter := createDNSAdapter(ctx, cfg)

	// Resolve DNS zone
	dnsZone := cfg.DNSZone
	if dnsZone == "" && cfg.CloudflareAPIToken != "" {
		log.Warn("DNS_ZONE is empty but Cloudflare adapter is configured — DNS operations will fail. Set DNS_ZONE in config.")
	}

	// Create business managers
	domainManager := domain.NewManager(domainRepo, dkimRepo, dnsAdapter, evtsMan, dnsZone)
	dkimManager := identity.NewDKIMManager(dkimRepo, domainRepo, dnsAdapter, evtsMan, dnsZone)
	spfManager := identity.NewSPFManager(domainRepo, dnsAdapter, dnsZone)
	dmarcManager := identity.NewDMARCManager(domainRepo, reputationSnapshotRepo, dnsAdapter, dnsZone)
	repAggregator := reputation.NewAggregator(deliveryEventRepo, complaintEventRepo, dmarcRecordRepo, reputationSnapshotRepo, evtsMan)
	actionExecutor := policy.NewActionExecutor(domainRepo, suppressionRepo, policyDecisionRepo, evtsMan)
	policyManager := policy.NewManager(policyRepo, deliveryEventRepo, complaintEventRepo, dmarcRecordRepo, reputationSnapshotRepo, actionExecutor, cacheMan)
	warmupManager := warmup.NewManager(warmupRepo, deliveryEventRepo, complaintEventRepo, cacheMan, evtsMan)
	dmarcIngester := feedback.NewDMARCIngester(dmarcRecordRepo)
	fblIngester := feedback.NewFBLIngester(complaintEventRepo, suppressionRepo, domainRepo)

	// Suppress unused variable warnings for managers used only via handlers
	_ = spfManager
	_ = dmarcManager

	// Create RPC handlers
	deliverabilityServer := handlers.NewDeliverabilityServer(
		domainManager, dkimManager, spfManager, dmarcManager,
		repAggregator, warmupManager,
		domainRepo, dkimRepo, poolRepo, ipRepo,
		nodeRepo, policyRepo, warmupRepo, suppressionRepo, reputationSnapshotRepo,
	)
	agentServer := handlers.NewAgentServer(nodeRepo, domainRepo, suppressionRepo, deliveryEventRepo)

	// Setup Connect RPC with interceptors
	interceptors, authErr := setupInterceptors(ctx, svc, cfg.AllowInsecure)
	if authErr != nil {
		log.WithError(authErr).Fatal("authentication setup failed — set OIDC config or ALLOW_INSECURE=true")
	}
	mux := handlers.NewRouter(deliverabilityServer, agentServer, dmarcIngester, interceptors, cfg.WebhookSecret, dbPool)

	// Build service options
	serviceOpts := []frame.Option{
		frame.WithHTTPHandler(mux),

		// Frame events (fast internal async)
		frame.WithRegisterEvents(
			events.NewReputationUpdated(policyManager),
			events.NewDomainStateChanged(),
			events.NewDKIMRotationNeeded(dkimManager),
		),

		// Queue subscribers (durable, long-running)
		frame.WithRegisterSubscriber(
			cfg.QueueDeliveryEventsName,
			cfg.QueueDeliveryEventsURI,
			events.NewDeliveryIngester(deliveryEventRepo),
		),
		frame.WithRegisterSubscriber(
			cfg.QueueDMARCSignalsName,
			cfg.QueueDMARCSignalsURI,
			events.NewDMARCIngester(dmarcIngester),
		),
		frame.WithRegisterSubscriber(
			cfg.QueueComplaintSignalsName,
			cfg.QueueComplaintSignalsURI,
			events.NewComplaintIngester(fblIngester),
		),
		frame.WithRegisterSubscriber(
			cfg.QueueReputationSignalsName,
			cfg.QueueReputationSignalsURI,
			events.NewReputationSignal(repAggregator),
		),
	}

	svc.Init(ctx, serviceOpts...)

	// Start background scheduler for periodic tasks
	sched := scheduler.NewScheduler(
		dkimManager, warmupManager,
		domainRepo, ipRepo, nodeRepo, warmupRepo,
		dbPool,
		cfg.BlocklistCheckIntervalMin,
	)
	go sched.Start(ctx)

	if err := svc.Run(ctx, ""); err != nil {
		log.WithError(err).Fatal("service exited with error")
	}
}

func handleMigration(ctx context.Context, dbManager datastore.Manager, cfg appconfig.Config) bool {
	if !cfg.DoDatabaseMigrate() {
		return false
	}

	if err := repository.Migrate(ctx, dbManager, cfg.GetDatabaseMigrationPath()); err != nil {
		util.Log(ctx).WithError(err).Fatal("migration failed")
	}
	return true
}

func createDNSAdapter(ctx context.Context, cfg appconfig.Config) dnsadapter.Adapter {
	if cfg.CloudflareAPIToken != "" {
		adapter, err := cloudflare.NewAdapter(cfg.CloudflareAPIToken)
		if err != nil {
			util.Log(ctx).WithError(err).Fatal("failed to create Cloudflare DNS adapter")
		}
		return adapter
	}

	util.Log(ctx).Warn("no DNS adapter configured, using fake adapter")
	return fake.NewAdapter()
}

func setupInterceptors(ctx context.Context, svc *frame.Service, allowInsecure bool) ([]connect.Interceptor, error) {
	sm := svc.SecurityManager()
	if sm == nil {
		if allowInsecure {
			util.Log(ctx).Warn("RUNNING WITHOUT AUTHENTICATION — ALLOW_INSECURE is enabled")
			return nil, nil
		}
		return nil, fmt.Errorf("SecurityManager not configured — set OIDC config or ALLOW_INSECURE=true")
	}

	authenticator := sm.GetAuthenticator(ctx)
	if authenticator == nil {
		if allowInsecure {
			util.Log(ctx).Warn("RUNNING WITHOUT AUTHENTICATION — authenticator unavailable, insecure mode enabled")
			return nil, nil
		}
		return nil, fmt.Errorf("authenticator not available — check OIDC configuration or set ALLOW_INSECURE=true")
	}

	interceptors, err := connectInterceptors.DefaultList(ctx, authenticator)
	if err != nil {
		if allowInsecure {
			util.Log(ctx).WithError(err).Warn("failed to create auth interceptors, running without auth (insecure mode)")
			return nil, nil
		}
		return nil, fmt.Errorf("failed to create auth interceptors: %w", err)
	}
	return interceptors, nil
}
