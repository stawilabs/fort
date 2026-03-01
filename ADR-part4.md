# Stawi Email — Implementation Guide Part 4

> Sections 14-17: Testing Strategy, Deployment & Docker, Common Mistakes, Glossary

---

## 14. Testing Strategy

### 14.1 Framework and Philosophy

We use **testify/suite** with **testcontainers** for all tests. Every test runs against real PostgreSQL and NATS instances — no mocks for infrastructure. This matches the antinvestor ecosystem exactly.

**Why real containers, not mocks?**
- GORM generates SQL that varies between PostgreSQL and SQLite — testing against SQLite hides bugs.
- NATS JetStream consumer behavior can't be meaningfully mocked (acknowledgment, redelivery, ordering).
- Testcontainers create isolated databases per test — no shared state, no flaky tests.
- The overhead is paid once per suite (container startup) not per test (database creation is ~5ms).

**Test pyramid for Stawi Email:**

```
                    ┌──────────────┐
                    │   E2E Tests  │  ← Few: full flow from API → MTA agent
                    │   (manual +  │     (Section 14.6)
                    │    CI nightly)│
                    ├──────────────┤
                    │ Integration  │  ← Most tests live here
                    │   Tests      │     Real DB + NATS + Frame service
                    │              │     (Section 14.3)
                    ├──────────────┤
                    │  Unit Tests  │  ← Pure logic only
                    │              │     Policy evaluator, ISP classifier,
                    │              │     EMA, SPF lookup counter, DMARC parser
                    │              │     (Section 14.2)
                    └──────────────┘
```

### 14.2 Unit Tests (No Containers)

Unit tests cover pure functions that have no infrastructure dependencies. These run instantly.

**What to unit test:**
- `pkg/isp/classify.go` — ISP classifier
- `apps/control-plane/service/business/reputation/scoring.go` — composite score calculation
- `apps/control-plane/service/business/reputation/ema.go` — EMA math
- `apps/control-plane/service/business/policy/evaluator.go` — condition evaluation (the `evaluateConditions` function)
- `apps/control-plane/service/business/identity/spf.go` — SPF lookup counting
- `apps/control-plane/service/business/feedback/dmarc_parser.go` — XML parsing

**Example: ISP classifier unit test**

```go
// pkg/isp/classify_test.go
package isp_test

import (
    "testing"

    "github.com/antinvestor/stawi-email/pkg/isp"
    "github.com/stretchr/testify/require"
)

func TestClassify(t *testing.T) {
    testCases := []struct {
        name     string
        domain   string
        expected string
    }{
        // Google domains
        {name: "gmail.com", domain: "gmail.com", expected: "gmail"},
        {name: "googlemail.com", domain: "googlemail.com", expected: "gmail"},
        {name: "case insensitive", domain: "GMAIL.COM", expected: "gmail"},
        {name: "with whitespace", domain: "  gmail.com  ", expected: "gmail"},

        // Microsoft domains
        {name: "outlook.com", domain: "outlook.com", expected: "outlook"},
        {name: "hotmail.com", domain: "hotmail.com", expected: "outlook"},
        {name: "live.com", domain: "live.com", expected: "outlook"},

        // Yahoo domains
        {name: "yahoo.com", domain: "yahoo.com", expected: "yahoo"},
        {name: "aol.com", domain: "aol.com", expected: "yahoo"},

        // Unknown → other
        {name: "corporate domain", domain: "company.com", expected: "other"},
        {name: "african ISP", domain: "safaricom.co.ke", expected: "other"},
        {name: "empty string", domain: "", expected: "other"},
    }

    for _, tc := range testCases {
        t.Run(tc.name, func(t *testing.T) {
            got := isp.Classify(tc.domain)
            require.Equal(t, tc.expected, got)
        })
    }
}
```

**Example: Policy condition evaluator unit test**

```go
// apps/control-plane/service/business/policy/evaluator_test.go
package policy_test

import (
    "testing"

    "github.com/antinvestor/stawi-email/apps/control-plane/service/business/policy"
    "github.com/stretchr/testify/require"
)

func TestEvaluateConditions(t *testing.T) {
    signals := policy.SignalContext{
        "bounce_rate_24h":    0.03,
        "complaint_rate_24h": 0.002,
        "dkim_pass_rate":     0.98,
        "domain":             "example.com",
        "volume_1h":          float64(500),
    }

    testCases := []struct {
        name       string
        conditions map[string]any
        expected   bool
    }{
        {
            name: "simple gt condition matches",
            conditions: map[string]any{
                "field": "bounce_rate_24h",
                "op":    "gt",
                "value": 0.02,
            },
            expected: true,
        },
        {
            name: "simple gt condition does not match",
            conditions: map[string]any{
                "field": "bounce_rate_24h",
                "op":    "gt",
                "value": 0.05,
            },
            expected: false,
        },
        {
            name: "AND group — all must match",
            conditions: map[string]any{
                "all": []any{
                    map[string]any{"field": "bounce_rate_24h", "op": "gt", "value": 0.02},
                    map[string]any{"field": "complaint_rate_24h", "op": "gt", "value": 0.001},
                },
            },
            expected: true,
        },
        {
            name: "AND group — one fails",
            conditions: map[string]any{
                "all": []any{
                    map[string]any{"field": "bounce_rate_24h", "op": "gt", "value": 0.02},
                    map[string]any{"field": "complaint_rate_24h", "op": "gt", "value": 0.01}, // Fails: 0.002 < 0.01
                },
            },
            expected: false,
        },
        {
            name: "OR group — one matches is enough",
            conditions: map[string]any{
                "any": []any{
                    map[string]any{"field": "bounce_rate_24h", "op": "gt", "value": 0.10}, // Fails
                    map[string]any{"field": "complaint_rate_24h", "op": "gt", "value": 0.001}, // Matches
                },
            },
            expected: true,
        },
        {
            name: "missing signal — condition does not match",
            conditions: map[string]any{
                "field": "nonexistent_field",
                "op":    "gt",
                "value": 0.0,
            },
            expected: false,
        },
        {
            name: "string equality",
            conditions: map[string]any{
                "field": "domain",
                "op":    "eq",
                "value": "example.com",
            },
            expected: true,
        },
        {
            name: "in operator",
            conditions: map[string]any{
                "field": "domain",
                "op":    "in",
                "value": []any{"example.com", "test.com"},
            },
            expected: true,
        },
        {
            name: "nested AND inside OR",
            conditions: map[string]any{
                "any": []any{
                    map[string]any{
                        "all": []any{
                            map[string]any{"field": "bounce_rate_24h", "op": "gt", "value": 0.50}, // Fails
                            map[string]any{"field": "dkim_pass_rate", "op": "lt", "value": 0.90},  // Fails
                        },
                    },
                    map[string]any{"field": "complaint_rate_24h", "op": "gt", "value": 0.001}, // Matches
                },
            },
            expected: true,
        },
    }

    for _, tc := range testCases {
        t.Run(tc.name, func(t *testing.T) {
            // evaluateConditions is an exported function for testing.
            // If you made it unexported, use a test helper or export it via a wrapper.
            got := policy.EvaluateConditions(tc.conditions, signals)
            require.Equal(t, tc.expected, got)
        })
    }
}
```

**Example: EMA unit test**

```go
// apps/control-plane/service/business/reputation/ema_test.go
package reputation_test

import (
    "testing"

    "github.com/antinvestor/stawi-email/apps/control-plane/service/business/reputation"
    "github.com/stretchr/testify/require"
)

func TestExponentialMovingAverage(t *testing.T) {
    t.Run("first value initializes EMA", func(t *testing.T) {
        ema := reputation.NewEMA(7) // α = 2/(7+1) = 0.25
        result := ema.Update(100.0)
        require.InDelta(t, 100.0, result, 0.001)
    })

    t.Run("EMA responds to sudden spike", func(t *testing.T) {
        ema := reputation.NewEMA(7)

        // Baseline: 10 days of 0.01% complaint rate
        for i := 0; i < 10; i++ {
            ema.Update(0.0001)
        }

        // Sudden spike to 0.5%
        result := ema.Update(0.005)

        // EMA should have moved toward the spike but not all the way
        // α = 0.25, so new = 0.25 * 0.005 + 0.75 * ~0.0001 ≈ 0.001325
        require.Greater(t, result, 0.001, "EMA should respond to spike")
        require.Less(t, result, 0.005, "EMA should dampen the spike")
    })

    t.Run("trend detection", func(t *testing.T) {
        require.Equal(t, "declining", reputation.DetectTrend(0.005, 0.002))
        require.Equal(t, "improving", reputation.DetectTrend(0.001, 0.005))
        require.Equal(t, "stable", reputation.DetectTrend(0.0021, 0.002))
        require.Equal(t, "stable", reputation.DetectTrend(0.0, 0.0))
    })
}
```

**Example: Composite reputation score unit test**

```go
// apps/control-plane/service/business/reputation/scoring_test.go
package reputation_test

import (
    "testing"

    "github.com/antinvestor/stawi-email/apps/control-plane/service/business/reputation"
    "github.com/stretchr/testify/require"
)

func TestComputeScore(t *testing.T) {
    testCases := []struct {
        name         string
        input        reputation.ScoreInput
        expectedBand string
        minScore     float64
        maxScore     float64
    }{
        {
            name: "perfect sender",
            input: reputation.ScoreInput{
                BounceRate:     0.001,
                DeferralRate:   0.01,
                ComplaintRate:  0.0001,
                DKIMPassRate:   1.0,
                SPFPassRate:    1.0,
                BlocklistCount: 0,
                EngagementRate: 0.3,
            },
            expectedBand: "EXCELLENT",
            minScore:     90,
            maxScore:     100,
        },
        {
            name: "terrible sender — blocklisted with high complaints",
            input: reputation.ScoreInput{
                BounceRate:     0.10,
                DeferralRate:   0.15,
                ComplaintRate:  0.01,
                DKIMPassRate:   0.50,
                SPFPassRate:    0.50,
                BlocklistCount: 3,
            },
            expectedBand: "CRITICAL",
            minScore:     0,
            maxScore:     20,
        },
        {
            name: "new domain — no data yet",
            input: reputation.ScoreInput{
                BounceRate:     0,
                DeferralRate:   0,
                ComplaintRate:  0,
                DKIMPassRate:   0,
                SPFPassRate:    0,
                BlocklistCount: 0,
            },
            // With all zeros: bounce 100, deferral 100, complaint 100,
            // DKIM 0, SPF 0, blocklist 100, engagement 0
            // Score depends on weights
            expectedBand: "FAIR",
            minScore:     40,
            maxScore:     70,
        },
    }

    for _, tc := range testCases {
        t.Run(tc.name, func(t *testing.T) {
            result := reputation.ComputeScore(tc.input)
            require.Equal(t, tc.expectedBand, result.Band)
            require.GreaterOrEqual(t, result.Score, tc.minScore)
            require.LessOrEqual(t, result.Score, tc.maxScore)
        })
    }
}
```

### 14.3 Integration Test Setup — The Test Suite Hierarchy

Integration tests use real PostgreSQL and NATS via testcontainers. We follow the exact same 3-layer inheritance pattern used across all antinvestor services.

**Layer 1: Internal base (shared across all apps in this repo)**

```go
// internal/tests/base_testsuite.go
package tests

import (
    "context"
    "testing"

    "github.com/pitabwire/frame/frametests"
    "github.com/pitabwire/frame/frametests/deps/testpostgres"
    "github.com/pitabwire/frame/frametests/deps/testnats"
    "github.com/pitabwire/frame/frametests/deps/definition"
    "github.com/pitabwire/util"
)

// BaseTestSuite is the root test suite for all Stawi Email tests.
// It starts PostgreSQL and NATS containers once per suite.
//
// To use this in your test file:
//   1. Embed this suite (or a layer-2 suite that embeds it)
//   2. Call suite.Run(t, &YourTestSuite{})
//   3. In each test, call bs.WithTestDependancies(t, func(t, dep) { ... })
type BaseTestSuite struct {
    frametests.FrameBaseTestSuite
}

// initResources creates the testcontainers.
// This is called ONCE when the suite starts.
// Both containers are reused for all tests — only the database is re-created per test.
func initResources(_ context.Context) []definition.TestResource {
    pg := testpostgres.NewWithOpts("stawi_email",
        definition.WithUserName("ant"),
        definition.WithPassword("s3cr3t"),
        definition.WithEnableLogging(false),
    )

    nats := testnats.NewWithOpts("stawi_nats",
        definition.WithUserName("ant"),
        definition.WithPassword("s3cr3t"),
        definition.WithEnableLogging(false),
    )

    return []definition.TestResource{pg, nats}
}

func init() {
    // Wire the init function into the suite.
    // FrameBaseTestSuite.SetupSuite() calls this to get the resource list.
    (&BaseTestSuite{}).InitResourceFunc = initResources
}

// SetupSuite starts containers. Called once before all tests.
func (bs *BaseTestSuite) SetupSuite() {
    bs.InitResourceFunc = initResources
    bs.FrameBaseTestSuite.SetupSuite()
}

// WithTestDependancies runs the given test function against each dependency configuration.
//
// We define two configurations:
//   - "default": PostgreSQL only (for tests that don't need NATS)
//   - "withQueue": PostgreSQL + NATS (for tests involving events/queues)
//
// Each configuration gets a UNIQUE randomised database prefix,
// so tests in different configurations don't interfere.
func (bs *BaseTestSuite) WithTestDependancies(
    t *testing.T,
    testFn func(*testing.T, *definition.DependencyOption),
) {
    allResources := bs.Resources()

    // Config 1: Just PostgreSQL
    defaultDeps := make([]definition.TestResource, 0)
    for _, r := range allResources {
        if r.IsDatabase() {
            defaultDeps = append(defaultDeps, r)
        }
    }

    // Config 2: PostgreSQL + NATS
    allDeps := allResources

    options := []*definition.DependencyOption{
        definition.NewDependancyOption("default",
            util.RandomAlphaNumericString(8), defaultDeps),
        definition.NewDependancyOption("withQueue",
            util.RandomAlphaNumericString(8), allDeps),
    }

    frametests.WithTestDependencies(t, options, testFn)
}
```

**Layer 2: App-level base (specific to control-plane app)**

```go
// apps/control-plane/tests/base_testsuite.go
package tests

import (
    "context"
    "testing"

    "github.com/antinvestor/stawi-email/apps/control-plane/config"
    "github.com/antinvestor/stawi-email/apps/control-plane/service/business/identity"
    "github.com/antinvestor/stawi-email/apps/control-plane/service/business/policy"
    "github.com/antinvestor/stawi-email/apps/control-plane/service/business/reputation"
    "github.com/antinvestor/stawi-email/apps/control-plane/service/business/warmup"
    "github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
    internalTests "github.com/antinvestor/stawi-email/internal/tests"
    "github.com/pitabwire/frame"
    "github.com/pitabwire/frame/datastore"
    "github.com/pitabwire/frame/frametests"
    "github.com/pitabwire/frame/frametests/deps/definition"
)

// ServiceResources holds all the dependencies that test methods need.
// CreateService() builds this — test methods consume it.
type ServiceResources struct {
    DomainRepo    *repository.DomainRepository
    DKIMRepo      *repository.DKIMKeyRepository
    IPPoolRepo    *repository.IPPoolRepository
    IPAddressRepo *repository.IPAddressRepository
    PolicyRepo    *repository.PolicyRepository
    TelemetryRepo *repository.TelemetryRepository
    WarmupRepo    *repository.WarmupPlanRepository

    IdentityBusiness  *identity.Manager
    PolicyEvaluator   *policy.Evaluator
    ReputationAgg     *reputation.Aggregator
    WarmupScheduler   *warmup.Scheduler
}

// BaseTestSuite extends the internal base with control-plane-specific setup.
type BaseTestSuite struct {
    internalTests.BaseTestSuite
}

// CreateService builds a fully-wired Frame service with all repositories and
// business logic for the control-plane app. This mirrors main.go exactly.
//
// It returns a triple: (service, context, resources).
// The service is already running (migrations applied, events registered).
// The resources struct has everything you need to call business methods or
// query the database directly.
//
// IMPORTANT: Each call gets a FRESH database (via GetRandomisedDS).
// Tests are fully isolated — no shared state between tests.
func (bs *BaseTestSuite) CreateService(
    t *testing.T,
    depOpts *definition.DependencyOption,
) (*frame.Service, context.Context, *ServiceResources) {
    ctx := t.Context()

    // Load config with safe test defaults
    cfg := config.ControlPlaneConfig{}
    cfg.DatabaseMigrate = true       // Auto-migrate in tests
    cfg.RunServiceSecurely = false   // No OAuth2 in tests
    cfg.ServerPort = ""              // No HTTP listener

    // Get a randomised database for this specific test
    dbResource := depOpts.ByIsDatabase(ctx)
    testDS, cleanup, err := dbResource.GetRandomisedDS(ctx, depOpts.Prefix())
    if err != nil {
        t.Fatalf("failed to create test database: %v", err)
    }
    t.Cleanup(func() { cleanup(ctx) })

    cfg.DatabasePrimaryURL = []string{testDS.String()}
    cfg.DatabaseReplicaURL = []string{testDS.String()}

    // Optionally wire up NATS if the dependency option provides it
    if queueResource := depOpts.ByIsQueue(ctx); queueResource != nil {
        queueDS := queueResource.GetDS(ctx)
        cfg.NATSUrl = queueDS.String()
    }

    // Build the Frame service — matches main.go initialization
    ctx, svc := frame.NewServiceWithContext(ctx,
        frame.WithConfig(&cfg),
        frame.WithDatastore(),
        frametests.WithNoopDriver(), // No HTTP server in tests
    )

    // Build repositories
    dbPool := svc.DatastoreManager().GetPool(ctx, datastore.DefaultPoolName)

    domainRepo := repository.NewDomainRepository(ctx, dbPool)
    dkimRepo := repository.NewDKIMKeyRepository(ctx, dbPool)
    ipPoolRepo := repository.NewIPPoolRepository(ctx, dbPool)
    ipAddressRepo := repository.NewIPAddressRepository(ctx, dbPool)
    policyRepo := repository.NewPolicyRepository(ctx, dbPool)
    telemetryRepo := repository.NewTelemetryRepository(ctx, dbPool)
    warmupRepo := repository.NewWarmupPlanRepository(ctx, dbPool)

    // Run migrations
    repository.Migrate(ctx, svc.DatastoreManager(), "../../migrations/0001")

    // Build business logic
    identityBusiness := identity.NewManager(domainRepo, dkimRepo, nil) // nil DNS adapter in tests
    reputationAgg := reputation.NewAggregator(telemetryRepo)
    actionExec := policy.NewActionExecutor(domainRepo, ipPoolRepo, nil, svc.EventsManager())
    policyEval := policy.NewEvaluator(policyRepo, telemetryRepo, svc.EventsManager(), actionExec)
    warmupSched := warmup.NewScheduler(warmupRepo, ipAddressRepo, telemetryRepo,
        svc.CacheManager(), svc.EventsManager())

    // Start the service (runs migrations, starts event consumers)
    if err := svc.Run(ctx, ""); err != nil {
        t.Fatalf("failed to start service: %v", err)
    }

    return svc, ctx, &ServiceResources{
        DomainRepo:        domainRepo,
        DKIMRepo:          dkimRepo,
        IPPoolRepo:        ipPoolRepo,
        IPAddressRepo:     ipAddressRepo,
        PolicyRepo:        policyRepo,
        TelemetryRepo:     telemetryRepo,
        WarmupRepo:        warmupRepo,
        IdentityBusiness:  identityBusiness,
        PolicyEvaluator:   policyEval,
        ReputationAgg:     reputationAgg,
        WarmupScheduler:   warmupSched,
    }
}
```

### 14.4 Writing Integration Tests

**Example: Domain CRUD integration test**

```go
// apps/control-plane/service/repository/domain_test.go
package repository_test

import (
    "testing"

    "github.com/antinvestor/stawi-email/apps/control-plane/service/models"
    "github.com/antinvestor/stawi-email/apps/control-plane/tests"
    "github.com/pitabwire/frame/frametests/deps/definition"
    "github.com/stretchr/testify/require"
    "github.com/stretchr/testify/suite"
)

type DomainRepoTestSuite struct {
    tests.BaseTestSuite
}

func TestDomainRepoSuite(t *testing.T) {
    suite.Run(t, new(DomainRepoTestSuite))
}

func (s *DomainRepoTestSuite) TestCreateAndGet() {
    s.WithTestDependancies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
        _, ctx, res := s.CreateService(t, dep)

        // Create a domain
        domain := &models.SendingDomain{
            TenantID: "tenant-1",
            Domain:   "test.example.com",
            State:    "PENDING_VERIFICATION",
        }
        err := res.DomainRepo.Create(ctx, domain)
        require.NoError(t, err)
        require.NotEmpty(t, domain.ID)

        // Retrieve it
        fetched, err := res.DomainRepo.GetByDomain(ctx, "test.example.com")
        require.NoError(t, err)
        require.Equal(t, "tenant-1", fetched.TenantID)
        require.Equal(t, "PENDING_VERIFICATION", fetched.State)
    })
}

func (s *DomainRepoTestSuite) TestSoftDelete() {
    s.WithTestDependancies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
        _, ctx, res := s.CreateService(t, dep)

        // Create and then soft-delete
        domain := &models.SendingDomain{
            TenantID: "tenant-1",
            Domain:   "delete-me.example.com",
            State:    "ACTIVE",
        }
        require.NoError(t, res.DomainRepo.Create(ctx, domain))
        require.NoError(t, res.DomainRepo.Delete(ctx, domain))

        // GetByDomain should NOT find soft-deleted records
        fetched, err := res.DomainRepo.GetByDomain(ctx, "delete-me.example.com")
        require.NoError(t, err)
        require.Nil(t, fetched)
    })
}
```

**Example: Policy evaluation integration test (with events)**

```go
// apps/control-plane/service/business/policy/evaluator_integration_test.go
package policy_test

import (
    "testing"
    "time"

    "github.com/antinvestor/stawi-email/apps/control-plane/service/models"
    "github.com/antinvestor/stawi-email/apps/control-plane/tests"
    "github.com/pitabwire/frame/frametests"
    "github.com/pitabwire/frame/frametests/deps/definition"
    "github.com/stretchr/testify/require"
    "github.com/stretchr/testify/suite"
)

type PolicyIntegrationSuite struct {
    tests.BaseTestSuite
}

func TestPolicyIntegrationSuite(t *testing.T) {
    suite.Run(t, new(PolicyIntegrationSuite))
}

func (s *PolicyIntegrationSuite) TestPolicyFiresPauseDomain() {
    s.WithTestDependancies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
        _, ctx, res := s.CreateService(t, dep)

        // Step 1: Create a domain
        domain := &models.SendingDomain{
            TenantID: "tenant-1",
            Domain:   "dangerous.example.com",
            State:    "ACTIVE",
        }
        require.NoError(t, res.DomainRepo.Create(ctx, domain))

        // Step 2: Create a policy that pauses domain on high complaint rate
        policy := &models.Policy{
            TenantID:        "tenant-1",
            Name:            "high-complaint-pause",
            State:           "ACTIVE",
            Priority:        10,
            CooldownSeconds: 0, // No cooldown for test
            Conditions: map[string]any{
                "field": "complaint_rate_24h",
                "op":    "gt",
                "value": 0.003,
            },
            Actions: map[string]any{
                "actions": []any{
                    map[string]any{"type": "pause_domain"},
                },
            },
        }
        require.NoError(t, res.PolicyRepo.Create(ctx, policy))

        // Step 3: Insert telemetry data that triggers the policy
        // (In real life this comes from feedback ingestion. Here we insert directly.)
        require.NoError(t, res.TelemetryRepo.InsertComplaintRate(ctx, "dangerous.example.com", 0.005))

        // Step 4: Evaluate
        err := res.PolicyEvaluator.EvaluateForDomain(ctx, "tenant-1", "dangerous.example.com")
        require.NoError(t, err)

        // Step 5: Verify the domain was paused
        // Use WaitForConditionWithResult because the pause action may involve
        // an async event depending on implementation
        updated, err := frametests.WaitForConditionWithResult(ctx,
            func() (*models.SendingDomain, error) {
                d, err := res.DomainRepo.GetByDomain(ctx, "dangerous.example.com")
                if err != nil || d == nil || d.State != "SUSPENDED" {
                    return nil, err
                }
                return d, nil
            },
            3*time.Second, 100*time.Millisecond,
        )
        require.NoError(t, err)
        require.NotNil(t, updated)
        require.Equal(t, "SUSPENDED", updated.State)
    })
}

func (s *PolicyIntegrationSuite) TestPolicyCooldown() {
    s.WithTestDependancies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
        _, ctx, res := s.CreateService(t, dep)

        domain := &models.SendingDomain{
            TenantID: "tenant-1",
            Domain:   "cooldown.example.com",
            State:    "ACTIVE",
        }
        require.NoError(t, res.DomainRepo.Create(ctx, domain))

        // Policy with 1-hour cooldown
        now := time.Now()
        policy := &models.Policy{
            TenantID:        "tenant-1",
            Name:            "test-cooldown",
            State:           "ACTIVE",
            Priority:        10,
            CooldownSeconds: 3600, // 1 hour
            LastFired:        &now, // Already fired just now
            Conditions: map[string]any{
                "field": "bounce_rate_24h",
                "op":    "gt",
                "value": 0.01,
            },
            Actions: map[string]any{
                "actions": []any{
                    map[string]any{"type": "pause_domain"},
                },
            },
        }
        require.NoError(t, res.PolicyRepo.Create(ctx, policy))

        // Insert data that would normally trigger
        require.NoError(t, res.TelemetryRepo.InsertBounceRate(ctx, "cooldown.example.com", 0.05))

        // Evaluate — should NOT fire because of cooldown
        err := res.PolicyEvaluator.EvaluateForDomain(ctx, "tenant-1", "cooldown.example.com")
        require.NoError(t, err)

        // Domain should still be ACTIVE
        fetched, err := res.DomainRepo.GetByDomain(ctx, "cooldown.example.com")
        require.NoError(t, err)
        require.Equal(t, "ACTIVE", fetched.State)
    })
}
```

### 14.5 Testing the DNS Adapter

The DNS adapter (Cloudflare, Route53) calls external APIs. For tests, use a **fake DNS adapter** that implements the same interface but stores records in memory.

```go
// apps/control-plane/service/business/identity/dns_adapter_fake.go
package identity

import (
    "context"
    "fmt"
    "sync"
)

// FakeDNSAdapter is an in-memory DNS adapter for tests.
// It records all operations so tests can verify what was called.
type FakeDNSAdapter struct {
    mu      sync.Mutex
    records map[string]map[string]string // zone → name → value
    calls   []DNSCall
}

type DNSCall struct {
    Method string
    Zone   string
    Name   string
    Type   string
    Value  string
}

func NewFakeDNSAdapter() *FakeDNSAdapter {
    return &FakeDNSAdapter{
        records: make(map[string]map[string]string),
    }
}

func (f *FakeDNSAdapter) UpsertRecord(ctx context.Context, zone, name, recordType, value string, ttl int) error {
    f.mu.Lock()
    defer f.mu.Unlock()

    if f.records[zone] == nil {
        f.records[zone] = make(map[string]string)
    }
    f.records[zone][name] = value
    f.calls = append(f.calls, DNSCall{
        Method: "UpsertRecord",
        Zone:   zone,
        Name:   name,
        Type:   recordType,
        Value:  value,
    })
    return nil
}

func (f *FakeDNSAdapter) DeleteRecord(ctx context.Context, zone, name, recordType string) error {
    f.mu.Lock()
    defer f.mu.Unlock()

    if f.records[zone] != nil {
        delete(f.records[zone], name)
    }
    f.calls = append(f.calls, DNSCall{Method: "DeleteRecord", Zone: zone, Name: name, Type: recordType})
    return nil
}

func (f *FakeDNSAdapter) GetRecord(ctx context.Context, zone, name, recordType string) (string, error) {
    f.mu.Lock()
    defer f.mu.Unlock()

    if f.records[zone] == nil {
        return "", fmt.Errorf("record not found")
    }
    val, ok := f.records[zone][name]
    if !ok {
        return "", fmt.Errorf("record not found")
    }
    return val, nil
}

// GetCalls returns all recorded DNS operations for assertion in tests.
func (f *FakeDNSAdapter) GetCalls() []DNSCall {
    f.mu.Lock()
    defer f.mu.Unlock()
    result := make([]DNSCall, len(f.calls))
    copy(result, f.calls)
    return result
}
```

**Usage in test:**

```go
func (s *IdentityIntegrationSuite) TestDKIMKeyCreation() {
    s.WithTestDependancies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
        _, ctx, res := s.CreateService(t, dep)

        // Replace the DNS adapter with the fake
        fakeDNS := identity.NewFakeDNSAdapter()
        res.IdentityBusiness.SetDNSAdapter(fakeDNS)

        // Generate DKIM key for a domain
        err := res.IdentityBusiness.GenerateDKIMKey(ctx, "tenant-1", "example.com")
        require.NoError(t, err)

        // Verify a TXT record was "created" in the fake DNS
        calls := fakeDNS.GetCalls()
        require.Len(t, calls, 1)
        require.Equal(t, "UpsertRecord", calls[0].Method)
        require.Contains(t, calls[0].Name, "._domainkey.example.com")
        require.Contains(t, calls[0].Value, "v=DKIM1")
    })
}
```

### 14.6 End-to-End Test (Manual + CI Nightly)

E2E tests verify the complete flow: API request → control plane → MTA agent → delivery telemetry → policy evaluation. These are expensive and run only in CI nightly or manually.

```go
// e2e/full_flow_test.go
//
// This test requires docker-compose to be running with:
//   - control-plane service
//   - postfix-agent
//   - PostgreSQL, NATS, Valkey
//
// Run with: go test -tags=e2e ./e2e/ -v -timeout=5m
//go:build e2e

package e2e

import (
    "testing"
    "time"

    "github.com/stretchr/testify/require"
    // Connect RPC client imports
)

func TestFullDomainOnboarding(t *testing.T) {
    // Step 1: Create a tenant via API
    client := newTestClient("http://localhost:8080")

    tenant, err := client.CreateTenant(ctx, &CreateTenantRequest{Name: "E2E Test"})
    require.NoError(t, err)

    // Step 2: Add a sending domain
    domain, err := client.AddDomain(ctx, &AddDomainRequest{
        TenantID: tenant.ID,
        Domain:   "e2e-test.example.com",
    })
    require.NoError(t, err)
    require.Equal(t, "PENDING_VERIFICATION", domain.State)

    // Step 3: Verify DNS records were created
    // (Check Cloudflare via API or mock DNS server)

    // Step 4: Verify domain status progresses to ACTIVE
    require.Eventually(t, func() bool {
        d, _ := client.GetDomain(ctx, domain.ID)
        return d.State == "ACTIVE"
    }, 30*time.Second, 1*time.Second)
}
```

### 14.7 Running Tests

**Commands:**

```bash
# Run all tests (sequential packages — required for testcontainers)
go test -p 1 -v ./... -timeout=5m

# Run a specific suite
go test -p 1 -v ./apps/control-plane/service/business/policy/ -run TestPolicyIntegrationSuite

# Run only unit tests (fast, no containers)
go test -v ./pkg/... -timeout=30s

# Run with coverage
go test -p 1 -v ./... -coverprofile=coverage.out -timeout=5m
go tool cover -html=coverage.out -o coverage.html

# Run E2E tests (requires docker-compose up)
go test -tags=e2e -v ./e2e/ -timeout=5m
```

**Rules:**
- Always use `-p 1` for integration tests. Testcontainers share Docker resources — parallel packages cause port conflicts.
- Always set a generous `-timeout`. Container startup can take 10-30 seconds on first run.
- Unit tests (in `pkg/`) don't need `-p 1` and can run in parallel.

---

## 15. Deployment & Docker

### 15.1 Dockerfile — Control Plane

```dockerfile
# apps/control-plane/Dockerfile
ARG TARGETOS=linux
ARG TARGETARCH=amd64

# ---------- Builder ----------
FROM golang:1.25 AS builder

LABEL maintainer="Stawi Email <team@stawi.email>"
WORKDIR /app

ARG REPOSITORY
ARG VERSION=dev
ARG REVISION=none
ARG BUILDTIME

# Download dependencies first (cached layer)
COPY go.mod go.sum ./
RUN go mod download

# Copy only what this app needs
COPY ./apps/control-plane ./apps/control-plane
COPY ./internal ./internal
COPY ./pkg ./pkg
COPY ./proto ./proto

# Build a static binary
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -trimpath \
     -ldflags="-s -w \
         -X github.com/pitabwire/frame/version.Repository=${REPOSITORY} \
         -X github.com/pitabwire/frame/version.Version=${VERSION} \
         -X github.com/pitabwire/frame/version.Commit=${REVISION} \
         -X github.com/pitabwire/frame/version.Date=${BUILDTIME}" \
     -o /app/binary ./apps/control-plane/cmd/main.go

# ---------- Final ----------
FROM cgr.dev/chainguard/static:latest

LABEL maintainer="Stawi Email <team@stawi.email>"
USER 65532:65532

EXPOSE 80

LABEL org.opencontainers.image.title="Stawi Email Control Plane"
LABEL org.opencontainers.image.version=$VERSION
LABEL org.opencontainers.image.revision=$REVISION
LABEL org.opencontainers.image.created=$BUILDTIME
LABEL org.opencontainers.image.source=$REPOSITORY

WORKDIR /
COPY --from=builder /app/binary /stawi-control-plane
COPY --from=builder /app/apps/control-plane/migrations /migrations

ENTRYPOINT ["/stawi-control-plane"]
```

**Why these choices:**
- `cgr.dev/chainguard/static` — no shell, no package manager, no libc. The smallest possible attack surface. All antinvestor services use this.
- `USER 65532:65532` — the nonroot user baked into Chainguard images. Never run as root.
- `CGO_ENABLED=0` — static binary, no C dependencies. Required for Chainguard/distroless.
- `-trimpath` — removes local filesystem paths from the binary (security + reproducibility).
- `-ldflags="-s -w"` — strips debug symbols and DWARF tables (smaller binary).
- Version ldflags inject build metadata into `github.com/pitabwire/frame/version.*` — available via the `/version` health endpoint.
- Migrations copied alongside binary — the same image handles both migration jobs and runtime.

### 15.2 Dockerfile — Postfix Agent

```dockerfile
# apps/postfix-agent/Dockerfile
ARG TARGETOS=linux
ARG TARGETARCH=amd64

FROM golang:1.25 AS builder
WORKDIR /app

ARG REPOSITORY
ARG VERSION=dev
ARG REVISION=none
ARG BUILDTIME

COPY go.mod go.sum ./
RUN go mod download

COPY ./apps/postfix-agent ./apps/postfix-agent
COPY ./internal ./internal
COPY ./pkg ./pkg

RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -trimpath \
     -ldflags="-s -w \
         -X github.com/pitabwire/frame/version.Repository=${REPOSITORY} \
         -X github.com/pitabwire/frame/version.Version=${VERSION} \
         -X github.com/pitabwire/frame/version.Commit=${REVISION} \
         -X github.com/pitabwire/frame/version.Date=${BUILDTIME}" \
     -o /app/binary ./apps/postfix-agent/cmd/main.go

FROM cgr.dev/chainguard/static:latest
USER 65532:65532
EXPOSE 10025 10026

LABEL org.opencontainers.image.title="Stawi Email Postfix Agent"

WORKDIR /
COPY --from=builder /app/binary /stawi-postfix-agent

ENTRYPOINT ["/stawi-postfix-agent"]
```

Note: The Postfix agent exposes two ports — 10025 for the policy delegation server, 10026 for the TCP transport map server.

### 15.3 docker-compose.yml — Local Development

```yaml
# docker-compose.yml
# Usage: docker compose up -d
# This starts all infrastructure dependencies for local development.

services:
  # ─── PostgreSQL ───
  postgres:
    image: postgres:16
    environment:
      POSTGRES_DB: stawi_email
      POSTGRES_USER: stawi
      POSTGRES_PASSWORD: stawi_dev
    ports:
      - "5432:5432"
    volumes:
      - pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U stawi"]
      interval: 5s
      timeout: 3s
      retries: 5

  # ─── NATS with JetStream ───
  nats:
    image: nats:latest
    command: ["--jetstream", "--store_dir=/data", "-DVV"]
    ports:
      - "4222:4222"   # Client connections
      - "8222:8222"   # Monitoring dashboard
    volumes:
      - natsdata:/data
    healthcheck:
      test: ["CMD", "nats-server", "--signal", "ldm=healthz"]
      interval: 5s
      timeout: 3s
      retries: 5

  # ─── Valkey (Redis-compatible cache) ───
  valkey:
    image: valkey/valkey:latest
    ports:
      - "6379:6379"
    volumes:
      - valkeydata:/data
    healthcheck:
      test: ["CMD", "valkey-cli", "ping"]
      interval: 5s
      timeout: 3s
      retries: 5

volumes:
  pgdata:
  natsdata:
  valkeydata:
```

### 15.4 Environment Variables

```bash
# .env.example — copy to .env for local development
# Never commit the .env file.

# ─── Core ───
HTTP_PORT=8080
DO_MIGRATION=true

# ─── PostgreSQL (via Frame datastore.Manager) ───
DATABASE_URL=postgres://stawi:stawi_dev@localhost:5432/stawi_email?sslmode=disable

# ─── NATS (via Frame queue.Manager / events.Manager) ───
NATS_URL=nats://localhost:4222

# ─── Valkey (via Frame cache.Manager) ───
CACHE_URL=redis://localhost:6379

# ─── OAuth2 / OIDC (via Frame security.Manager) ───
# Disable for local dev. Enable when deploying with Ory Hydra.
RUN_SERVICE_SECURELY=false
# OAUTH2_SERVICE_URI=http://hydra:4444
# OAUTH2_SERVICE_ADMIN_URI=http://hydra:4445
# OAUTH2_JWT_VERIFY_AUDIENCE=stawi_email

# ─── Cloudflare DNS Adapter ───
CLOUDFLARE_API_TOKEN=your-token-here
CLOUDFLARE_ZONE_IDS=zone1,zone2

# ─── Google Postmaster Tools ───
# GOOGLE_POSTMASTER_CREDENTIALS=/path/to/service-account.json

# ─── OpenTelemetry (optional for local dev) ───
# OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4317
# OTEL_SERVICE_NAME=stawi-control-plane
```

### 15.5 Kubernetes Deployment

Stawi Email deploys via the shared antinvestor `colony` Helm chart, or via raw Kubernetes manifests with kustomize overlays.

**Namespace and migration job:**

```yaml
# kubernetes/base/namespace.yaml
apiVersion: v1
kind: Namespace
metadata:
  name: stawi-email
---
# kubernetes/base/migration-job.yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: stawi-email-migrate
  namespace: stawi-email
  annotations:
    # FluxCD runs this before the deployment
    helm.toolkit.fluxcd.io/hook: pre-install,pre-upgrade
spec:
  backoffLimit: 3
  template:
    spec:
      restartPolicy: OnFailure
      containers:
        - name: migrate
          image: ghcr.io/antinvestor/stawi-email-control-plane:latest
          env:
            - name: DO_MIGRATION
              value: "true"
            - name: DATABASE_URL
              valueFrom:
                secretKeyRef:
                  name: stawi-email-db
                  key: url
          resources:
            requests:
              memory: "64Mi"
              cpu: "100m"
            limits:
              memory: "128Mi"
      securityContext:
        runAsNonRoot: true
        seccompProfile:
          type: RuntimeDefault
```

**Deployment:**

```yaml
# kubernetes/base/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: stawi-email-control-plane
  namespace: stawi-email
spec:
  replicas: 2
  selector:
    matchLabels:
      app: stawi-email-control-plane
  template:
    metadata:
      labels:
        app: stawi-email-control-plane
    spec:
      containers:
        - name: control-plane
          image: ghcr.io/antinvestor/stawi-email-control-plane:latest
          ports:
            - containerPort: 80
              name: http
          env:
            - name: HTTP_PORT
              value: "80"
            - name: DATABASE_URL
              valueFrom:
                secretKeyRef:
                  name: stawi-email-db
                  key: url
            - name: NATS_URL
              valueFrom:
                secretKeyRef:
                  name: stawi-email-nats
                  key: url
            - name: CACHE_URL
              valueFrom:
                secretKeyRef:
                  name: stawi-email-valkey
                  key: url
            - name: RUN_SERVICE_SECURELY
              value: "true"
            - name: OAUTH2_SERVICE_URI
              value: "http://hydra.auth.svc.cluster.local:4444"
            - name: OAUTH2_JWT_VERIFY_AUDIENCE
              value: "stawi_email"
            # ─── OpenTelemetry ───
            - name: OTEL_EXPORTER_OTLP_ENDPOINT
              value: "http://otel-collector.observability.svc.cluster.local:4317"
            - name: OTEL_SERVICE_NAME
              value: "stawi-email-control-plane"
            - name: OTEL_RESOURCE_ATTRIBUTES
              value: "k8s.namespace.name=stawi-email,k8s.pod.name=$(POD_NAME)"
            - name: POD_NAME
              valueFrom:
                fieldRef:
                  fieldPath: metadata.name
          resources:
            requests:
              memory: "128Mi"
              cpu: "100m"
            limits:
              memory: "512Mi"
              cpu: "500m"
          readinessProbe:
            httpGet:
              path: /healthz
              port: http
            initialDelaySeconds: 5
            periodSeconds: 10
          livenessProbe:
            httpGet:
              path: /healthz
              port: http
            initialDelaySeconds: 15
            periodSeconds: 20
      securityContext:
        runAsNonRoot: true
        runAsUser: 65532
        runAsGroup: 65532
        fsGroup: 65532
        seccompProfile:
          type: RuntimeDefault
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: kubernetes.io/hostname
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: stawi-email-control-plane
```

**Service + Gateway API route:**

```yaml
# kubernetes/base/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: stawi-email-control-plane
  namespace: stawi-email
spec:
  selector:
    app: stawi-email-control-plane
  ports:
    - port: 80
      targetPort: http
      protocol: TCP
---
# kubernetes/base/httproute.yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: stawi-email-api
  namespace: stawi-email
spec:
  parentRefs:
    - name: envoy-gateway
      namespace: gateway
  hostnames:
    - "api.stawi.email"
  rules:
    - matches:
        - path:
            type: PathPrefix
            value: /
      backendRefs:
        - name: stawi-email-control-plane
          port: 80
---
# For Connect RPC (gRPC transport)
apiVersion: gateway.networking.k8s.io/v1
kind: GRPCRoute
metadata:
  name: stawi-email-grpc
  namespace: stawi-email
spec:
  parentRefs:
    - name: envoy-gateway
      namespace: gateway
  hostnames:
    - "grpc.stawi.email"
  rules:
    - backendRefs:
        - name: stawi-email-control-plane
          port: 80
```

**HPA and PDB:**

```yaml
# kubernetes/base/hpa.yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: stawi-email-control-plane
  namespace: stawi-email
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: stawi-email-control-plane
  minReplicas: 2
  maxReplicas: 10
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 80
    - type: Resource
      resource:
        name: memory
        target:
          type: Utilization
          averageUtilization: 80
---
# kubernetes/base/pdb.yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: stawi-email-control-plane
  namespace: stawi-email
spec:
  minAvailable: "50%"
  selector:
    matchLabels:
      app: stawi-email-control-plane
```

### 15.6 Postfix Agent Deployment

The Postfix agent runs as a **DaemonSet** — one instance per node that runs Postfix. It communicates with Postfix on the same node via localhost.

```yaml
# kubernetes/base/postfix-agent-daemonset.yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: stawi-postfix-agent
  namespace: stawi-email
spec:
  selector:
    matchLabels:
      app: stawi-postfix-agent
  template:
    metadata:
      labels:
        app: stawi-postfix-agent
    spec:
      # Only schedule on nodes labeled for Postfix
      nodeSelector:
        stawi.email/mta: "postfix"
      containers:
        - name: postfix-agent
          image: ghcr.io/antinvestor/stawi-email-postfix-agent:latest
          ports:
            - containerPort: 10025
              name: policy
              hostPort: 10025    # Postfix connects to localhost:10025
            - containerPort: 10026
              name: transport
              hostPort: 10026    # Postfix connects to localhost:10026
          env:
            - name: CONTROL_PLANE_URL
              value: "http://stawi-email-control-plane.stawi-email.svc.cluster.local"
            - name: NATS_URL
              valueFrom:
                secretKeyRef:
                  name: stawi-email-nats
                  key: url
            - name: CACHE_URL
              valueFrom:
                secretKeyRef:
                  name: stawi-email-valkey
                  key: url
          resources:
            requests:
              memory: "64Mi"
              cpu: "50m"
            limits:
              memory: "256Mi"
              cpu: "200m"
      securityContext:
        runAsNonRoot: true
        runAsUser: 65532
```

### 15.7 CI/CD Workflows

**Test workflow:**

```yaml
# .github/workflows/run_tests.yml
name: Test
on: [push]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v6
      - uses: actions/setup-go@v6
        with:
          go-version: 'stable'
      - name: Set up gotestfmt
        uses: gotesttools/gotestfmt-action@v2
      - name: Run tests with coverage
        env:
          GOTOOLCHAIN: go1.25.0+auto
        run: go test -p 1 -json -v ./... 2>&1 | gotestfmt -hide all
```

**Release workflow (tag-triggered):**

```yaml
# .github/workflows/release.yml
name: Release docker images for all apps
on:
  push:
    tags: ["v*.*.*"]

jobs:
  # Step 1: Discover all Dockerfiles dynamically
  build-matrix:
    runs-on: ubuntu-latest
    outputs:
      apps: ${{ steps.set-matrix.outputs.apps }}
    steps:
      - uses: actions/checkout@v6
      - id: set-matrix
        run: |
          APPS=$(find ./apps -name "Dockerfile" -exec dirname {} \; | sed 's|^\./||' | jq -R -s -c 'split("\n")[:-1]')
          echo "apps=$APPS" >> $GITHUB_OUTPUT

  # Step 2: Build and push each app
  build-and-push-images:
    needs: build-matrix
    runs-on: ubuntu-latest
    strategy:
      matrix:
        app: ${{ fromJson(needs.build-matrix.outputs.apps) }}
    permissions:
      contents: read
      packages: write
    steps:
      - uses: actions/checkout@v6

      - name: Extract app name
        id: app-info
        run: |
          APP_NAME=$(basename "${{ matrix.app }}")
          if [[ "${{ matrix.app }}" == "apps/control-plane" ]]; then
            IMAGE_NAME="${{ github.repository }}"
          else
            IMAGE_NAME="${{ github.repository }}-${APP_NAME}"
          fi
          echo "image_name=${IMAGE_NAME}" >> $GITHUB_OUTPUT

      - uses: docker/login-action@v3
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}

      - uses: docker/metadata-action@v5
        id: meta
        with:
          images: ghcr.io/${{ steps.app-info.outputs.image_name }}
          tags: |
            type=semver,pattern={{version}}
            type=semver,pattern={{major}}.{{minor}}
            type=sha

      - uses: docker/build-push-action@v6
        with:
          context: ./
          file: ./${{ matrix.app }}/Dockerfile
          push: true
          tags: ${{ steps.meta.outputs.tags }}
          build-args: |
            BUILDTIME=${{ github.event.head_commit.timestamp }}
            VERSION=${{ github.ref_name }}
            REVISION=${{ github.sha }}
            REPOSITORY=${{ github.server_url }}/${{ github.repository }}
```

**Lint workflow with auto-fix:**

```yaml
# .github/workflows/golangci-lint.yml
name: golangci-lint
on:
  pull_request:
    branches: [main]

jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v6
      - uses: actions/setup-go@v6
        with:
          go-version: 'stable'
      - name: Run golangci-lint
        id: lint
        continue-on-error: true
        run: |
          golangci-lint run --timeout=5m --out-format=github-actions ./...
          if [ $? -ne 0 ]; then
            echo "lint_failed=true" >> $GITHUB_OUTPUT
          fi
      - name: Auto-fix lint issues
        if: failure() && steps.lint.outputs.lint_failed == 'true'
        uses: anthropics/claude-code-action@v1
        with:
          claude_code_oauth_token: ${{ secrets.CLAUDE_CODE_OAUTH_TOKEN }}
          prompt: "Fix all golangci-lint errors. Run golangci-lint to verify."
```

### 15.8 Makefile

```makefile
# Makefile
.PHONY: help dev stop test lint build clean proto

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

dev: ## Start local infrastructure (PostgreSQL, NATS, Valkey)
	docker compose up -d --remove-orphans

stop: ## Stop local infrastructure
	docker compose down

test: ## Run all tests
	go test -p 1 -v ./... -timeout=5m

test-unit: ## Run unit tests only (fast, no containers)
	go test -v ./pkg/... -timeout=30s

test-cover: ## Run tests with coverage report
	go test -p 1 -v ./... -coverprofile=coverage.out -timeout=5m
	go tool cover -html=coverage.out -o coverage.html

lint: ## Run linter
	golangci-lint run --timeout=5m ./...

proto: ## Generate protobuf code
	buf generate

build: clean lint test ## Build all binaries
	CGO_ENABLED=0 go build -trimpath -o bin/control-plane ./apps/control-plane/cmd/main.go
	CGO_ENABLED=0 go build -trimpath -o bin/postfix-agent ./apps/postfix-agent/cmd/main.go

clean: ## Remove build artifacts
	rm -rf bin/ coverage.out coverage.html

fmt: ## Format code
	gofmt -s -w .
	goimports -w .
```

---

## 16. Common Mistakes & How to Avoid Them

This section lists mistakes that are easy to make when building this system. Each one has bitten a real team. Read this before starting.

### 16.1 Database Mistakes

| Mistake | What Happens | How to Avoid |
|---------|-------------|--------------|
| **Not partitioning telemetry tables** | Table grows to billions of rows. Queries become slow. Vacuuming takes hours. | Use `PARTITION BY RANGE (created_at)` from day one (see Section 4). Create partitions monthly. |
| **Missing indexes on tenant_id** | Every query does a full table scan for multi-tenant isolation. | Add `(tenant_id)` or `(tenant_id, domain)` composite indexes to every table. |
| **Using `TEXT` for IP addresses** | Can't do CIDR range queries. No validation. | Use `INET` type for IP addresses. PostgreSQL validates format and supports `<<` (contained by) operator. |
| **Forgetting soft deletes** | GORM's `DeletedAt` field is already there (from `data.BaseModel`), but raw SQL queries bypass it. | Always use GORM's query methods, or add `WHERE deleted_at IS NULL` to all raw SQL. |
| **Not using `ON CONFLICT` for telemetry upserts** | Duplicate delivery events cause double-counting. | Use `INSERT ... ON CONFLICT (message_id) DO UPDATE` or ignore duplicates. |

### 16.2 NATS / Event Mistakes

| Mistake | What Happens | How to Avoid |
|---------|-------------|--------------|
| **Not acknowledging messages** | NATS redelivers the message after timeout. The consumer processes it twice. | Always call `msg.Ack()` after successful processing. Never forget `msg.Nack()` on failure. |
| **Processing before Ack** | If the consumer crashes mid-processing, the message is lost (already acked). | Process first, then Ack. If processing fails, Nack (or let the ack timeout). |
| **Giant event payloads** | NATS has a 1MB default message limit. Embedding full email bodies in events breaks. | Events should carry references (IDs, domains), not full data. The consumer fetches details from the database. |
| **No consumer group name** | Every service instance gets a copy of every message. 3 replicas = 3x processing. | Always use a durable consumer group name. Frame's `queue.SubscribeWorker` handles this — specify `QueueGroupName()`. |
| **Ignoring NATS backpressure** | If consumers are slow, JetStream buffers grow. Eventually memory is exhausted. | Set `MaxAckPending` on consumers. Monitor consumer lag via NATS monitoring (port 8222). |

### 16.3 DNS / DKIM Mistakes

| Mistake | What Happens | How to Avoid |
|---------|-------------|--------------|
| **Deleting old DKIM key before new one propagates** | Emails signed with the old key fail verification during propagation window. ISPs see DKIM failure → reputation drops. | Dual-sign with both old and new keys for 7 days. Only delete old key after verifying propagation (Section 7). |
| **SPF record exceeds 10 lookups** | RFC 7208 hard limit. Receivers that enforce it will permerror your SPF, which falls back to `NONE` → DMARC alignment fails. | Count lookups recursively. Prefer subdomain strategy over flattening (Section 7). |
| **TXT record exceeds 255 bytes in single string** | DNS TXT records have a 255-byte per-string limit. Long DKIM keys must be split into multiple quoted strings. | Split TXT values into 255-byte chunks: `"v=DKIM1; k=rsa; p=MIIB..." "...rest of key"`. |
| **Hardcoding DNS TTL too high** | TTL of 86400 (24h) means DKIM rotation takes a day to propagate. | Use TTL 300 (5 minutes) for DKIM and SPF records. The propagation check confirms actual propagation regardless. |
| **Not escaping semicolons in DNS values** | Some DNS providers treat `;` as a comment delimiter. | Always provide the full TXT value as a single string to the API. Don't rely on the provider's UI escaping. |

### 16.4 Policy Engine Mistakes

| Mistake | What Happens | How to Avoid |
|---------|-------------|--------------|
| **No cooldown on policies** | A policy fires, pauses a domain. Reputation signal doesn't change yet (data lags). Next evaluation fires again. And again. | Every policy must have a `cooldown_seconds` (minimum 300 = 5 minutes). |
| **Policy actions are not idempotent** | Pausing an already-paused domain returns an error. The policy engine logs errors on every cycle. | Every action must be a no-op if the state is already correct (Section 12.2). |
| **Cycle: policy A triggers condition for policy B and vice versa** | Infinite loop: policy A pauses domain → bounce rate changes → policy B unpauses → policy A fires again. | Cycle detection counts (entity, action) pairs. If > 3 in 5 minutes, halt all evaluation for that entity (Section 12.1). |
| **Evaluating policies on every single delivery event** | At 100K emails/hour, that's 100K policy evaluations per hour. Too expensive. | Batch delivery events per minute. Evaluate policies once per batch, not once per email. Complaint events evaluate immediately (they're rare and critical). |

### 16.5 Warmup Mistakes

| Mistake | What Happens | How to Avoid |
|---------|-------------|--------------|
| **Warming all ISPs at the same rate** | Gmail, Outlook, and Yahoo have different sensitivities. Yahoo is more aggressive at blocking new IPs. | Per-ISP warmup schedules. Gmail can be more aggressive (double volume every 2 days). Yahoo should ramp slower (1.5x every 3 days). |
| **Advancing warmup day without checking health** | Volume ramps while bounce rate is high. ISP sees: "this IP is sending more AND bouncing more" → blocklist. | Health gates must ALL pass before advancing (Section 13.1). If deferral > 5% or bounce > 2%, hold the current day. |
| **Using database for per-email quota checks** | Quota check happens on EVERY outbound email. Database query for each = 5-20ms latency per email. At 10K emails/min, that's the database doing 170 extra queries/sec. | Use Valkey atomic counters. `INCR` is < 1ms. The database is only used for the daily AdvanceDay check. |
| **Not handling Valkey failure gracefully** | If Valkey is down, every email gets rejected because quota can't be checked. | Graceful degradation: if Valkey is unreachable, allow the email through. Better to slightly exceed warmup quota than to stop all sending. |

### 16.6 Feedback Ingestion Mistakes

| Mistake | What Happens | How to Avoid |
|---------|-------------|--------------|
| **Parsing DMARC reports without deduplication** | The same report is emailed multiple times (retries, forwarding). You count the same data twice. | Hash the report content (SHA-256 of the XML). Store the hash. Skip if already seen (Section 10). |
| **Assuming FBL format is always ARF** | Gmail doesn't send ARF. It uses `Feedback-ID` headers and the Postmaster Tools API. | Handle each ISP separately: ARF parser for Yahoo/Microsoft, Feedback-ID extractor for Gmail (Section 10). |
| **Treating DMARC report `<count>` as complaint count** | The `<count>` field in DMARC aggregate reports is message count, not complaint count. It shows how many messages matched that row's authentication results. | DMARC reports tell you about authentication pass/fail rates, NOT complaint rates. Complaint data comes from FBLs. |
| **Not handling gzip AND zip for DMARC** | RFC says DMARC reports can be gzip or zip compressed. If you only handle gzip, you miss ~30% of reports. | Try gzip first, fall back to zip. Check the MIME type of the attachment (Section 10). |

### 16.7 General Go Mistakes

| Mistake | What Happens | How to Avoid |
|---------|-------------|--------------|
| **Accessing Frame infrastructure directly** | You import `database/sql` or `github.com/nats-io/nats.go` directly instead of using Frame managers. | Never import infrastructure packages directly. Always use `datastore.Manager`, `queue.Manager`, `cache.Manager`. Frame handles pooling, observability, and lifecycle. |
| **Goroutine leaks** | You spawn a goroutine that blocks on a channel forever. Memory grows slowly. | Use Frame's `workerpool.Manager` for background tasks. It handles lifecycle and cancellation. |
| **Ignoring context cancellation** | A handler starts a long operation but doesn't check `ctx.Done()`. The client disconnects but the server keeps working. | Pass `ctx` everywhere. Check `ctx.Err()` in loops. Use `select` with `ctx.Done()` for blocking operations. |
| **Returning `error` without wrapping** | Debugging is impossible because you don't know where the error originated. | Always wrap: `fmt.Errorf("loading domain %s: %w", domain, err)`. The `%w` verb preserves the original error for `errors.Is()` / `errors.As()`. |
| **Not using `apperrors.Error` for retriable errors** | The event system can't distinguish between transient failures (retry) and permanent failures (dead-letter). | Use `apperrors.NewRetriable(err)` for transient errors (network timeout, temporary DNS failure). Use `apperrors.New(err)` for permanent errors (invalid data). |

---

## 17. Glossary

Terms used throughout the Stawi Email codebase and documentation. If you encounter a term you don't understand, check here first.

### Email Authentication

| Term | Definition |
|------|-----------|
| **SPF** (Sender Policy Framework) | DNS TXT record that lists which IP addresses are allowed to send email for a domain. Receivers check `Return-Path` domain's SPF record to see if the sending IP is authorized. RFC 7208. |
| **DKIM** (DomainKeys Identified Mail) | Cryptographic signature added to email headers. The sender signs with a private key; the receiver verifies using a public key published in DNS. Proves the email wasn't modified in transit. RFC 6376. |
| **DMARC** (Domain-based Message Authentication, Reporting, and Conformance) | Policy published in DNS that tells receivers what to do when SPF and DKIM fail. Also requests aggregate reports be sent to the domain owner. RFC 7489. |
| **DKIM Selector** | The identifier used to find the DKIM public key in DNS. The DNS record is at `selector._domainkey.example.com`. We use date-based selectors: `s202602`. |
| **DKIM Rotation** | The process of generating a new DKIM key pair, publishing the new public key, dual-signing for a grace period, then removing the old key. Done periodically (every 90 days) or on compromise. |
| **SPF 10-Lookup Limit** | RFC 7208 mandates that SPF evaluation must not exceed 10 DNS lookups (including `include:`, `a`, `mx`, `redirect`). Exceeding this causes a `permerror` result. |
| **DMARC Alignment** | For DMARC to pass, either SPF or DKIM must "align" — meaning the authenticated domain matches the `From:` header domain. Relaxed alignment allows subdomains; strict requires exact match. |
| **BIMI** (Brand Indicators for Message Identification) | DNS record that lets senders display their brand logo in email clients. Requires DMARC enforcement (`p=quarantine` or `p=reject`). |
| **ARC** (Authenticated Received Chain) | Extension to DKIM/SPF/DMARC that preserves authentication results across forwarding hops. Helps legitimate forwarded email pass DMARC. RFC 8617. |

### Email Delivery

| Term | Definition |
|------|-----------|
| **MTA** (Mail Transfer Agent) | Server software that sends and receives email via SMTP. Examples: Postfix, Haraka, PowerMTA, Postal. Stawi Email sits above the MTA, controlling its behavior. |
| **Bounce** | An email that was rejected by the receiving server. **Hard bounce**: permanent rejection (e.g., address doesn't exist, `550 5.1.1`). **Soft bounce**: temporary rejection (e.g., mailbox full, `450 4.2.2`). |
| **Deferral** | A temporary rejection by the receiving server (4xx SMTP code). The MTA will retry later. High deferral rates indicate the receiving ISP is throttling you. |
| **FBL** (Feedback Loop) | A system where ISPs notify senders when recipients mark their email as spam. The notification is sent as an ARF report (RFC 5965). Not all ISPs support FBLs. |
| **ARF** (Abuse Reporting Format) | The standard format for FBL reports. A multipart MIME message with 3 parts: human-readable description, machine-readable report, and the original message headers. RFC 5965. |
| **Complaint Rate** | The percentage of delivered emails that recipients report as spam. Google's threshold is 0.3% — above this, your domain reputation degrades rapidly. |
| **IP Warmup** | The process of gradually increasing sending volume from a new IP address. ISPs are suspicious of new IPs that suddenly send large volumes. Warmup builds trust by demonstrating consistent, low-complaint sending at increasing volumes. |
| **Sending Reputation** | An opaque score that ISPs assign to sending IPs and domains. Based on bounce rates, complaint rates, engagement, authentication, and other signals. Determines whether your email reaches the inbox, spam, or is rejected. |
| **Blocklist** (formerly "Blacklist") | A database of IP addresses or domains known to send spam. ISPs and enterprise mail servers check blocklists to decide whether to accept email. Examples: Spamhaus SBL/XBL, Barracuda, SORBS. |
| **Throttling** | Limiting the rate of outbound email to a specific ISP. Done voluntarily (warmup quotas) or involuntarily (ISP sends 4xx responses to slow you down). |

### Infrastructure

| Term | Definition |
|------|-----------|
| **Control Plane** | The central service that manages policies, DNS records, reputation scoring, and warmup schedules. Does not send email itself. |
| **MTA Agent** | A lightweight process that runs alongside an MTA (Postfix, Haraka) and communicates with the control plane. Enforces policies locally, reports telemetry. |
| **Policy Delegation** | Postfix feature where Postfix asks an external TCP service (the agent) whether to accept, reject, or defer each email. Protocol: `name=value\n` pairs. |
| **Transport Map** | Postfix feature for dynamic mail routing. The agent tells Postfix which relay to use for each recipient domain. Protocol: `get key\n` → `200 value\n`. |
| **IP Pool** | A group of IP addresses used for sending email. Pools provide isolation between tenants and between different types of email (transactional vs. marketing). |
| **Multi-tenant** | Multiple customers (tenants) share the same infrastructure but are isolated from each other. One tenant's bad reputation must not affect another tenant's delivery. |

### ISP-Specific

| Term | Definition |
|------|-----------|
| **Google Postmaster Tools** | Google's API and dashboard showing sending reputation, spam rates, and authentication results for Gmail. The v2 API provides domain reputation, spam rate, and compliance data. |
| **Microsoft SNDS** (Smart Network Data Services) | Microsoft's portal showing mail traffic data, spam results, and complaint feedback for Outlook.com/Hotmail. Provides per-IP data. |
| **Microsoft JMRP** (Junk Mail Reporting Program) | Microsoft's FBL program. You register your sending IPs and receive ARF reports when Outlook users mark your email as junk. |
| **Yahoo CFL** (Complaint Feedback Loop) | Yahoo's FBL program. Matches complaints to senders by DKIM selector domain, not sending IP. You must register each DKIM signing domain. |
| **Feedback-ID** | A header Gmail uses instead of traditional ARF FBLs. Format: `Feedback-ID: a:b:c:senderid`. Gmail reports complaint aggregates per Feedback-ID combination. |

### Stawi Email-Specific

| Term | Definition |
|------|-----------|
| **Signal** | Any metric used for policy evaluation: bounce rate, complaint rate, DKIM pass rate, blocklist status, etc. Signals are collected into a `SignalContext` map. |
| **Policy** | A rule that maps conditions (signal thresholds) to actions (pause, throttle, alert). Policies are the core product of Stawi Email. |
| **Warmup Schedule** | A per-ISP plan that defines daily sending limits for a new IP. Example: Day 1 = 100 emails to Gmail, Day 2 = 300, Day 3 = 600, etc. |
| **Health Gate** | A condition that must be met before advancing to the next warmup day. Gates include: volume achieved ≥ 80%, deferral rate < 5%, bounce rate < 2%, no blocklist hits. |
| **Reputation Band** | A human-readable classification of a reputation score: EXCELLENT (80-100), GOOD (60-80), FAIR (40-60), BAD (20-40), CRITICAL (0-20). |
| **EMA** (Exponential Moving Average) | A weighted average that gives more importance to recent values. Used for trend detection: comparing 7-day EMA (responsive) to 30-day EMA (stable) reveals whether metrics are improving, declining, or stable. |
| **Cycle Detection** | Safety mechanism in the policy engine. If the same entity (domain/IP) is affected by policy actions more than 3 times in 5 minutes, evaluation halts to prevent infinite loops. |
| **Dual-Signing** | During DKIM key rotation, emails are signed with both the old and new keys simultaneously. This ensures no verification failures during DNS propagation. |
| **Graceful Degradation** | When a dependency (Valkey, NATS) is temporarily unavailable, the system continues with reduced functionality rather than stopping entirely. Example: if Valkey is down, warmup quota checks allow all emails through (slightly exceeding quotas is better than blocking all sending). |

---

*This concludes the Stawi Email Implementation Guide. The four parts cover:*

| Document | Sections | Topics |
|----------|----------|--------|
| **ADR.md** | 1-3 | Project setup, code patterns, protobuf API definitions |
| **ADR-part2.md** | 4-9 | Data models, service init, DNS adapter, identity manager, Postfix agent, Haraka plugin |
| **ADR-part3.md** | 10-13 | Feedback ingestion, reputation aggregator, policy engine, warmup scheduler |
| **ADR-part4.md** | 14-17 | Testing strategy, deployment, common mistakes, glossary |
