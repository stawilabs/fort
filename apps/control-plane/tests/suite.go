package tests

import (
	"context"
	"os"
	"path/filepath"
	"runtime"
	"testing"

	"github.com/pitabwire/frame"
	"github.com/pitabwire/frame/config"
	"github.com/pitabwire/frame/datastore"
	"github.com/pitabwire/frame/frametests"
	"github.com/pitabwire/frame/frametests/definition"
	"github.com/stretchr/testify/require"

	dnsadapter "github.com/antinvestor/stawi-email/adapters/dns"
	"github.com/antinvestor/stawi-email/adapters/dns/fake"
	appconfig "github.com/antinvestor/stawi-email/apps/control-plane/config"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/domain"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/feedback"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/identity"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/policy"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/reputation"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/warmup"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
	internaltests "github.com/antinvestor/stawi-email/internal/tests"
)

// BaseTestSuite provides a fully-wired test environment for control-plane tests.
type BaseTestSuite struct {
	internaltests.BaseTestSuite
}

// ServiceResources holds all instantiated repositories and business managers for tests.
type ServiceResources struct {
	DomainRepo             repository.DomainRepository
	DKIMRepo               repository.DKIMKeyRepository
	PoolRepo               repository.IPPoolRepository
	IPRepo                 repository.IPAddressRepository
	NodeRepo               repository.MTANodeRepository
	PolicyRepo             repository.PolicyRepository
	WarmupRepo             repository.WarmupPlanRepository
	SuppressionRepo        repository.SuppressionRepository
	DeliveryEventRepo      repository.DeliveryEventRepository
	ComplaintEventRepo     repository.ComplaintEventRepository
	DMARCRecordRepo        repository.DMARCRecordRepository
	ReputationSnapshotRepo repository.ReputationSnapshotRepository
	PolicyDecisionRepo     repository.PolicyDecisionRepository

	DNSAdapter    dnsadapter.Adapter
	DomainManager *domain.Manager
	DKIMManager   *identity.DKIMManager
	SPFManager    *identity.SPFManager
	DMARCManager  *identity.DMARCManager
	RepAggregator *reputation.Aggregator
	PolicyManager *policy.Manager
	WarmupManager *warmup.Manager
	DMARCIngester *feedback.DMARCIngester
	FBLIngester   *feedback.FBLIngester
}

// CreateService initializes a frame service with all repositories and business
// managers wired up, backed by a real PostgreSQL testcontainer.
//
//nolint:funlen // Integration test wiring intentionally mirrors the production service graph.
func (bs *BaseTestSuite) CreateService(
	t *testing.T,
	depOpts *definition.DependencyOption,
) (*frame.Service, context.Context, *ServiceResources) {
	ctx := t.Context()

	cfg, err := config.FromEnv[appconfig.Config]()
	require.NoError(t, err)

	cfg.LogLevel = "debug"
	cfg.DatabaseMigrate = true
	cfg.DatabaseTraceQueries = false
	cfg.RunServiceSecurely = false
	cfg.ServerPort = ""

	// Get randomized database from testcontainer
	res := depOpts.ByIsDatabase(ctx)
	testDS, cleanup, err := res.GetRandomisedDS(ctx, depOpts.Prefix())
	require.NoError(t, err)
	t.Cleanup(func() { cleanup(ctx) })

	cfg.DatabasePrimaryURL = []string{testDS.String()}
	cfg.DatabaseReplicaURL = []string{testDS.String()}

	ctx, svc := frame.NewServiceWithContext(ctx,
		frame.WithConfig(&cfg),
		frame.WithDatastore(),
		frame.WithCacheManager(),
		frametests.WithNoopDriver(),
	)

	workMan := svc.WorkManager()
	evtsMan := svc.EventsManager()
	cacheMan := svc.CacheManager()
	dbPool := svc.DatastoreManager().GetPool(ctx, datastore.DefaultPoolName)
	require.NotNil(t, dbPool)

	// Run migrations — resolve path relative to this source file so tests
	// work regardless of which package directory `go test` is invoked from.
	// Apply each numbered subdirectory under migrations/ in lexicographic
	// order so new migrations get picked up automatically.
	_, thisFile, _, _ := runtime.Caller(0)
	migrationsRoot := filepath.Join(filepath.Dir(thisFile), "..", "migrations")
	migDirs, err := os.ReadDir(migrationsRoot)
	require.NoError(t, err)
	for _, entry := range migDirs {
		if !entry.IsDir() {
			continue
		}
		migErr := repository.Migrate(ctx, svc.DatastoreManager(), filepath.Join(migrationsRoot, entry.Name()))
		require.NoError(t, migErr)
	}

	err = svc.Run(ctx, "")
	require.NoError(t, err)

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

	// Create business managers with fake DNS adapter
	dnsAdapter := fake.NewAdapter()
	dnsZone := "test.example.com"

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

	resources := &ServiceResources{
		DomainRepo:             domainRepo,
		DKIMRepo:               dkimRepo,
		PoolRepo:               poolRepo,
		IPRepo:                 ipRepo,
		NodeRepo:               nodeRepo,
		PolicyRepo:             policyRepo,
		WarmupRepo:             warmupRepo,
		SuppressionRepo:        suppressionRepo,
		DeliveryEventRepo:      deliveryEventRepo,
		ComplaintEventRepo:     complaintEventRepo,
		DMARCRecordRepo:        dmarcRecordRepo,
		ReputationSnapshotRepo: reputationSnapshotRepo,
		PolicyDecisionRepo:     policyDecisionRepo,

		DNSAdapter:    dnsAdapter,
		DomainManager: domainManager,
		DKIMManager:   dkimManager,
		SPFManager:    spfManager,
		DMARCManager:  dmarcManager,
		RepAggregator: repAggregator,
		PolicyManager: policyManager,
		WarmupManager: warmupManager,
		DMARCIngester: dmarcIngester,
		FBLIngester:   fblIngester,
	}

	return svc, ctx, resources
}
