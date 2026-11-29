package main

import (
	"context"
	"errors"
	"fmt"

	"connectrpc.com/connect/v2"
	"github.com/antinvestor/common/v3"
	"github.com/pitabwire/frame/v3"
	fconfig "github.com/pitabwire/frame/v3/config"
	"github.com/pitabwire/frame/v3/datastore"
	connectInterceptors "github.com/pitabwire/frame/v3/security/interceptors/connect"
	"github.com/pitabwire/util"

	fileserviceadapter "github.com/stawilabs/fort/adapters/external/fileservice"
	"github.com/stawilabs/fort/adapters/external/smtprelay"

	dnsadapter "github.com/stawilabs/fort/adapters/dns"
	"github.com/stawilabs/fort/adapters/dns/cloudflare"
	appconfig "github.com/stawilabs/fort/apps/control-plane/config"
	"github.com/stawilabs/fort/apps/control-plane/service/business/domain"
	"github.com/stawilabs/fort/apps/control-plane/service/business/feedback"
	"github.com/stawilabs/fort/apps/control-plane/service/business/identity"
	mailbiz "github.com/stawilabs/fort/apps/control-plane/service/business/mail"
	"github.com/stawilabs/fort/apps/control-plane/service/business/policy"
	"github.com/stawilabs/fort/apps/control-plane/service/business/reputation"
	"github.com/stawilabs/fort/apps/control-plane/service/business/scheduler"
	"github.com/stawilabs/fort/apps/control-plane/service/business/warmup"
	"github.com/stawilabs/fort/apps/control-plane/service/events"
	"github.com/stawilabs/fort/apps/control-plane/service/handlers"
	"github.com/stawilabs/fort/apps/control-plane/service/repository"
)

//nolint:funlen // main composes the production service graph in one place.
func main() {
	ctx := context.Background()

	cfg, err := fconfig.LoadWithOIDC[appconfig.Config](ctx)
	if err != nil {
		util.Log(ctx).WithError(err).Fatal("failed to load configuration")
	}

	if cfg.Name() == "" {
		cfg.ServiceName = "stawi-email-control-plane"
	}
	if readinessErr := cfg.ValidateProductionReadiness(); readinessErr != nil {
		util.Log(ctx).WithError(readinessErr).Fatal("invalid production configuration")
	}

	ctx, svc := frame.NewServiceWithContext(ctx,
		frame.WithConfig(&cfg),
		frame.WithSystemPrincipalAllowGlobal(repository.SystemPrincipalService),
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
		log.Error("database pool is nil — check DATABASE_PRIMARY_URL")
		return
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
	mailMessageRepo := repository.NewMailMessageRepository(ctx, dbPool, workMan)
	messageAttachmentRepo := repository.NewMessageAttachmentRepository(ctx, dbPool, workMan)

	// Create DNS adapter
	dnsAdapter, err := createDNSAdapter(ctx, cfg)
	if err != nil {
		log.WithError(err).Fatal("failed to configure DNS adapter")
	}
	dnsZone := cfg.DNSZone

	// Create business managers
	domainManager := domain.NewManager(domainRepo, dkimRepo, dnsAdapter, evtsMan, dnsZone)
	dkimManager := identity.NewDKIMManager(dkimRepo, domainRepo, dnsAdapter, evtsMan, dnsZone)
	spfManager := identity.NewSPFManager(domainRepo, dnsAdapter, dnsZone)
	dmarcManager := identity.NewDMARCManager(domainRepo, reputationSnapshotRepo, dnsAdapter, dnsZone)
	repAggregator := reputation.NewAggregator(
		deliveryEventRepo,
		complaintEventRepo,
		dmarcRecordRepo,
		reputationSnapshotRepo,
		domainRepo,
		evtsMan,
	)
	actionExecutor := policy.NewActionExecutor(domainRepo, suppressionRepo, policyDecisionRepo, evtsMan)
	policyManager := policy.NewManager(
		policyRepo,
		deliveryEventRepo,
		complaintEventRepo,
		dmarcRecordRepo,
		reputationSnapshotRepo,
		actionExecutor,
		cacheMan,
	)
	warmupManager := warmup.NewManager(warmupRepo, deliveryEventRepo, complaintEventRepo, cacheMan, evtsMan)
	dmarcIngester := feedback.NewDMARCIngester(dmarcRecordRepo, domainRepo)
	fblIngester := feedback.NewFBLIngester(complaintEventRepo, suppressionRepo, domainRepo)
	fileStore, err := createFilesServiceClient(ctx, cfg)
	if err != nil {
		log.WithError(err).Warn("files service unavailable, mail storage APIs will fail until configured")
	}
	mailManager := mailbiz.NewManager(
		mailMessageRepo,
		messageAttachmentRepo,
		fileStoreAdapter(fileStore),
		smtprelay.New(cfg.SMTPRelayAddress, cfg.SMTPRelayUsername, cfg.SMTPRelayPassword),
	)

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
	agentServer := handlers.NewAgentServer(nodeRepo, domainRepo, suppressionRepo, deliveryEventRepo, ipRepo, warmupRepo,
		handlers.AgentIdentity{
			ServiceNames: cfg.AgentServiceNames,
			ProfileIDs:   cfg.AgentProfileIDs,
			Insecure:     cfg.AllowInsecure,
		})
	mailServer := handlers.NewMailServer(mailManager, cfg.MailIngressToken, cfg.MaxMessageBytes)

	// Setup Connect RPC with interceptors
	interceptors, authErr := setupInterceptors(ctx, svc, cfg.AllowInsecure)
	if authErr != nil {
		log.WithError(authErr).Fatal("authentication setup failed — set OIDC config or ALLOW_INSECURE=true")
	}
	mux := handlers.NewRouter(
		deliverabilityServer,
		agentServer,
		mailServer,
		dmarcIngester,
		interceptors,
		cfg.WebhookSecret,
		dbPool,
	)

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
			events.NewDeliveryIngester(deliveryEventRepo, domainRepo),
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

	if runErr := svc.Run(ctx, ""); runErr != nil {
		log.WithError(runErr).Fatal("service exited with error")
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

func createDNSAdapter(_ context.Context, cfg appconfig.Config) (dnsadapter.Adapter, error) {
	if cfg.CloudflareAPIToken != "" {
		adapter, err := cloudflare.NewAdapter(cfg.CloudflareAPIToken)
		if err != nil {
			return nil, fmt.Errorf("create Cloudflare DNS adapter: %w", err)
		}
		return adapter, nil
	}
	return nil, errors.New("no real DNS adapter configured")
}

func createFilesServiceClient(ctx context.Context, cfg appconfig.Config) (*fileserviceadapter.Client, error) {
	if cfg.FilesServiceURI == "" {
		return nil, errors.New("FILES_SERVICE_URI not configured")
	}
	return fileserviceadapter.NewClient(ctx, cfg, common.ServiceTarget{
		Endpoint:              cfg.FilesServiceURI,
		WorkloadAPITargetPath: cfg.FilesServiceWorkloadAPITargetPath,
	})
}

func fileStoreAdapter(client *fileserviceadapter.Client) mailbiz.FileStore {
	if client == nil {
		return nil
	}
	return filesStoreWrapper{client: client}
}

type filesStoreWrapper struct {
	client *fileserviceadapter.Client
}

func (w filesStoreWrapper) Upload(ctx context.Context, req mailbiz.FileUpload) (*mailbiz.StoredFile, error) {
	resp, err := w.client.Upload(ctx, fileserviceadapter.UploadRequest{
		FileName:       req.FileName,
		ContentType:    req.ContentType,
		Content:        req.Content,
		OrganizationID: req.OrganizationID,
		Labels:         req.Labels,
		IdempotencyKey: req.IdempotencyKey,
	})
	if err != nil {
		return nil, err
	}
	return &mailbiz.StoredFile{
		MediaID:    resp.MediaID,
		ServerName: resp.ServerName,
		ContentURI: resp.ContentURI,
	}, nil
}

func setupInterceptors(
	ctx context.Context,
	svc *frame.Service,
	allowInsecure bool,
) ([]connect.ServerInterceptor, error) {
	sm := svc.SecurityManager()
	if sm == nil {
		if allowInsecure {
			util.Log(ctx).Warn("RUNNING WITHOUT AUTHENTICATION — ALLOW_INSECURE is enabled")
			return nil, nil
		}
		return nil, errors.New("SecurityManager not configured — set OIDC config or ALLOW_INSECURE=true")
	}

	authenticator := sm.GetAuthenticator(ctx)
	if authenticator == nil {
		if allowInsecure {
			util.Log(ctx).Warn("RUNNING WITHOUT AUTHENTICATION — authenticator unavailable, insecure mode enabled")
			return nil, nil
		}
		return nil, errors.New("authenticator not available — check OIDC configuration or set ALLOW_INSECURE=true")
	}

	interceptors, err := connectInterceptors.DefaultList(ctx, authenticator)
	if err != nil {
		if allowInsecure {
			util.Log(ctx).
				WithError(err).
				Warn("failed to create auth interceptors, running without auth (insecure mode)")
			return nil, nil
		}
		return nil, fmt.Errorf("failed to create auth interceptors: %w", err)
	}
	return interceptors, nil
}
