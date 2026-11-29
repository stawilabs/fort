package handlers_test

import (
	"context"
	"encoding/json"
	"os"
	"path/filepath"
	"runtime"
	"testing"
	"time"

	"connectrpc.com/connect/v2"
	"github.com/pitabwire/frame/v3/frametests/definition"
	"github.com/pitabwire/frame/v3/security"
	"github.com/pitabwire/util"
	"github.com/stretchr/testify/require"
	"google.golang.org/protobuf/types/known/timestamppb"

	deliverabilityv1 "github.com/stawilabs/fort/gen/go/deliverability/v1"

	"github.com/stawilabs/fort/apps/control-plane/service/events"
	"github.com/stawilabs/fort/apps/control-plane/service/handlers"
	"github.com/stawilabs/fort/apps/control-plane/service/models"
	"github.com/stawilabs/fort/apps/control-plane/service/repository"
	apptests "github.com/stawilabs/fort/apps/control-plane/tests"
)

// Telemetry about a sending domain belongs to the domain's tenant and
// partition, whoever reports it: the MTA agent's service account, a queue
// consumer or a webhook carry their own (or no) tenancy. If rows took the
// reporter's partition, RLS would hide them from the domain's owner.

const ownedDomain = "owned.example.com"

type ownership struct {
	owner context.Context
	agent context.Context
	res   *apptests.ServiceResources
}

func (s *HandlersTestSuite) setupOwnership(t *testing.T, dep *definition.DependencyOption) ownership {
	_, ctx, res := s.CreateService(t, dep)
	owner := s.WithAuthClaims(ctx, "t-owner", "p-owner", "u-owner")
	require.NoError(t, res.DomainRepo.Create(owner, &models.SendingDomain{Domain: ownedDomain, State: "ACTIVE"}))
	return ownership{
		owner: owner,
		agent: s.WithAuthClaims(ctx, "t-agent", "p-agent", "agent-sa"),
		res:   res,
	}
}

func requireOwned(t *testing.T, tenantID, partitionID string) {
	t.Helper()
	require.Equal(t, "t-owner", tenantID)
	require.Equal(t, "p-owner", partitionID)
}

// testAgentService is the agent service name the test AgentServer admits.
const testAgentService = "stawi-email-agent"

// agentCtx returns claims of the MTA agent's service account, whose own
// tenant differs from the domain owner's.
func agentCtx(ctx context.Context) context.Context {
	claims := &security.AuthenticationClaims{
		TenantID: "t-agent", PartitionID: "p-agent", ServiceName: testAgentService,
	}
	claims.Subject = "agent-sa"
	return claims.ClaimsToContext(ctx)
}

func newTestAgentServer(res *apptests.ServiceResources) *handlers.AgentServer {
	return handlers.NewAgentServer(res.NodeRepo, res.DomainRepo, res.SuppressionRepo,
		res.DeliveryEventRepo, res.IPRepo, res.WarmupRepo,
		handlers.AgentIdentity{ServiceNames: []string{testAgentService}})
}

func deliveryFor(queueID string) *deliverabilityv1.ReportDeliveryRequest {
	return &deliverabilityv1.ReportDeliveryRequest{
		Events: []*deliverabilityv1.DeliveryEvent{{
			MtaNodeId: "node-1", QueueId: queueID, SenderDomain: ownedDomain,
			RecipientDomain: "gmail.com", Status: "bounced", Timestamp: timestamppb.Now(),
		}},
	}
}

func (s *HandlersTestSuite) TestOwnership_AgentReportDeliveryStampedFromDomain() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		o := s.setupOwnership(t, dep)
		agent := newTestAgentServer(o.res)

		resp, err := agent.ReportDelivery(agentCtx(o.owner), deliveryFor("own-q1"))
		require.NoError(t, err)
		require.EqualValues(t, 1, resp.GetAccepted())

		rows, err := o.res.DeliveryEventRepo.GetAllBy(o.owner, map[string]any{"queue_id": "own-q1"}, 0, 10)
		require.NoError(t, err)
		require.Len(t, rows, 1, "the domain owner sees the agent's delivery event")
		requireOwned(t, rows[0].TenantID, rows[0].PartitionID)
	})
}

// TestAgentService_RefusesNonAgentCallers: AgentService writes telemetry as
// the owner of whatever domain it names, so a plain tenant user (or another
// service) must not reach it, or it could poison another tenant's
// reputation up to policy suspension.
func (s *HandlersTestSuite) TestAgentService_RefusesNonAgentCallers() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		o := s.setupOwnership(t, dep)
		agent := newTestAgentServer(o.res)

		attacker := s.WithAuthClaims(context.Background(), "t-attacker", "p-attacker", "u-attacker")
		otherService := (&security.AuthenticationClaims{TenantID: "t-x", ServiceName: "some-service"}).
			ClaimsToContext(context.Background())

		for name, ctx := range map[string]context.Context{
			"tenant user":   attacker,
			"other service": otherService,
			"no claims":     context.Background(),
		} {
			_, err := agent.ReportDelivery(ctx, deliveryFor("poison-q"))
			require.Error(t, err, name)
			require.Contains(t, []connect.Code{connect.CodePermissionDenied, connect.CodeUnauthenticated},
				connect.CodeOf(err), name)

			_, err = agent.PolicyCheck(
				ctx,
				&deliverabilityv1.PolicyCheckRequest{Sender: "a@" + ownedDomain, Recipient: "b@gmail.com"},
			)
			require.Error(t, err, name)
			_, err = agent.GetRouting(ctx, &deliverabilityv1.GetRoutingRequest{SenderDomain: ownedDomain})
			require.Error(t, err, name)
			_, err = agent.Heartbeat(ctx, &deliverabilityv1.NodeHeartbeatRequest{NodeId: "node-1"})
			require.Error(t, err, name)
		}

		rows, err := o.res.DeliveryEventRepo.GetAllBy(o.owner, map[string]any{"queue_id": "poison-q"}, 0, 10)
		require.NoError(t, err)
		require.Empty(t, rows, "no telemetry was written for the owner's domain")
	})
}

// TestAgentService_ProfilePinning: with AGENT_PROFILE_IDS set, a caller that
// reuses the agent's service name but is not a pinned profile is refused.
func (s *HandlersTestSuite) TestAgentService_ProfilePinning() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		o := s.setupOwnership(t, dep)
		agent := handlers.NewAgentServer(o.res.NodeRepo, o.res.DomainRepo, o.res.SuppressionRepo,
			o.res.DeliveryEventRepo, o.res.IPRepo, o.res.WarmupRepo,
			handlers.AgentIdentity{ServiceNames: []string{testAgentService}, ProfileIDs: []string{"pinned-agent"}})

		_, err := agent.ReportDelivery(agentCtx(context.Background()), deliveryFor("pin-q"))
		require.Equal(t, connect.CodePermissionDenied, connect.CodeOf(err))

		pinned := &security.AuthenticationClaims{
			TenantID:    "t-agent",
			ServiceName: testAgentService,
			ProfileID:   "pinned-agent",
		}
		_, err = agent.ReportDelivery(pinned.ClaimsToContext(context.Background()), deliveryFor("pin-q"))
		require.NoError(t, err)
	})
}

func (s *HandlersTestSuite) TestOwnership_DeliveryIngesterStampedFromDomain() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		o := s.setupOwnership(t, dep)
		ingester := events.NewDeliveryIngester(o.res.DeliveryEventRepo, o.res.DomainRepo)

		msg, err := json.Marshal(&models.DeliveryEvent{
			MTANodeID: "node-1", QueueID: "own-q2", SenderDomain: ownedDomain,
			RecipientDomain: "gmail.com", Status: "bounced", Timestamp: time.Now(),
		})
		require.NoError(t, err)
		require.NoError(t, ingester.Handle(o.agent, nil, msg))

		rows, err := o.res.DeliveryEventRepo.GetAllBy(o.owner, map[string]any{"queue_id": "own-q2"}, 0, 10)
		require.NoError(t, err)
		require.Len(t, rows, 1)
		requireOwned(t, rows[0].TenantID, rows[0].PartitionID)
	})
}

func (s *HandlersTestSuite) TestOwnership_AggregatorWritesStampedFromDomain() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		o := s.setupOwnership(t, dep)

		require.NoError(t, o.res.RepAggregator.ProcessDeliveryBatch(o.agent, []*models.DeliveryEvent{{
			MTANodeID: "node-1", QueueID: "own-q3", SenderDomain: ownedDomain,
			RecipientDomain: "gmail.com", Status: "bounced", DSNCode: "5.1.1", Timestamp: time.Now(),
		}}))
		require.NoError(t, o.res.RepAggregator.ProcessComplaint(o.agent, &models.ComplaintEvent{
			SenderDomain: ownedDomain, ISP: "gmail", FeedbackType: "abuse", Timestamp: time.Now(),
		}))
		snapshot, err := o.res.RepAggregator.ComputeAndStore(o.agent, ownedDomain)
		require.NoError(t, err)
		require.Positive(t, snapshot.BounceRate, "rates are computed from the owner's telemetry")

		evts, err := o.res.DeliveryEventRepo.GetAllBy(o.owner, map[string]any{"queue_id": "own-q3"}, 0, 10)
		require.NoError(t, err)
		require.Len(t, evts, 1)
		requireOwned(t, evts[0].TenantID, evts[0].PartitionID)

		complaints, err := o.res.ComplaintEventRepo.GetAllBy(
			o.owner,
			map[string]any{"sender_domain": ownedDomain},
			0,
			10,
		)
		require.NoError(t, err)
		require.Len(t, complaints, 1)
		requireOwned(t, complaints[0].TenantID, complaints[0].PartitionID)

		latest, err := o.res.ReputationSnapshotRepo.GetLatestByDomain(o.owner, ownedDomain)
		require.NoError(t, err)
		requireOwned(t, latest.TenantID, latest.PartitionID)
	})
}

func (s *HandlersTestSuite) TestOwnership_DMARCReportStampedFromDomain() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		o := s.setupOwnership(t, dep)

		// DMARC reports arrive on a webhook with no claims.
		count, err := o.res.DMARCIngester.ProcessReport(context.Background(), []byte(dmarcReportFor(ownedDomain)))
		require.NoError(t, err)
		require.Equal(t, 1, count)

		rows, err := o.res.DMARCRecordRepo.GetAllBy(o.owner, map[string]any{"domain": ownedDomain}, 0, 10)
		require.NoError(t, err)
		require.Len(t, rows, 1)
		requireOwned(t, rows[0].TenantID, rows[0].PartitionID)
	})
}

// runTelemetryBackfill executes migration 0005, the one-off telemetry
// tenancy backfill, as the migrate job would.
func runTelemetryBackfill(t *testing.T, res *apptests.ServiceResources) {
	t.Helper()
	_, thisFile, _, _ := runtime.Caller(0)
	sqlPath := filepath.Join(
		filepath.Dir(thisFile),
		"..",
		"..",
		"migrations",
		"0005",
		"20261130_telemetry_tenancy_backfill.sql",
	)
	sqlText, err := os.ReadFile(sqlPath)
	require.NoError(t, err)
	db := res.DBPool.DB(repository.SystemScope(context.Background(), "test: run backfill migration"), false)
	require.NoError(t, db.Exec(string(sqlText)).Error)
}

func (s *HandlersTestSuite) legacyDelivery(
	t *testing.T,
	res *apptests.ServiceResources,
	queueID, tenantID, partitionID string,
) {
	t.Helper()
	s.legacyDeliveryAt(t, res, ownedDomain, queueID, tenantID, partitionID, time.Time{})
}

// legacyDeliveryAt writes a legacy row for domain; a non-zero createdAt
// backdates it.
func (s *HandlersTestSuite) legacyDeliveryAt(
	t *testing.T, res *apptests.ServiceResources, domain, queueID, tenantID, partitionID string, createdAt time.Time,
) {
	t.Helper()
	row := &models.DeliveryEvent{
		MTANodeID: "node-1", QueueID: queueID, SenderDomain: domain,
		RecipientDomain: "gmail.com", Status: "delivered", Timestamp: time.Now(),
	}
	row.TenantID = tenantID
	row.PartitionID = partitionID
	if !createdAt.IsZero() {
		row.ID = util.IDString()
		row.CreatedAt = createdAt
		row.ModifiedAt = createdAt
		row.Version = 1 // keep the backdated CreatedAt
	}
	require.NoError(t, res.DeliveryEventRepo.CreateOrIgnore(
		repository.SystemScope(context.Background(), "test: legacy rows"), row))
}

func (s *HandlersTestSuite) deliveryTenancy(
	t *testing.T,
	res *apptests.ServiceResources,
	queueID string,
) (string, string) {
	t.Helper()
	rows, err := res.DeliveryEventRepo.GetAllBy(repository.SystemScope(context.Background(), "test: inspect"),
		map[string]any{"queue_id": queueID}, 0, 10)
	require.NoError(t, err)
	require.Len(t, rows, 1)
	return rows[0].TenantID, rows[0].PartitionID
}

// TestOwnership_BackfillStampsTelemetryFromDomain covers migration 0005:
// rows of the domain's own tenant get the domain's partition, rows with no
// tenant get the domain's tenancy, and rows of another tenant (history from
// before the domain changed hands) are left alone.
func (s *HandlersTestSuite) TestOwnership_BackfillStampsTelemetryFromDomain() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		o := s.setupOwnership(t, dep)

		s.legacyDelivery(t, o.res, "bf-agent-partition", "t-owner", "p-agent")
		s.legacyDelivery(t, o.res, "bf-no-tenant", "", "")
		s.legacyDelivery(t, o.res, "bf-previous-owner", "t-previous", "p-previous")

		rows, err := o.res.DeliveryEventRepo.GetAllBy(o.owner, map[string]any{"queue_id": "bf-agent-partition"}, 0, 10)
		require.NoError(t, err)
		require.Empty(t, rows, "precondition: the legacy row is hidden from the owner")

		runTelemetryBackfill(t, o.res)
		runTelemetryBackfill(t, o.res) // idempotent

		tenantID, partitionID := s.deliveryTenancy(t, o.res, "bf-agent-partition")
		requireOwned(t, tenantID, partitionID)
		tenantID, partitionID = s.deliveryTenancy(t, o.res, "bf-no-tenant")
		requireOwned(t, tenantID, partitionID)

		tenantID, partitionID = s.deliveryTenancy(t, o.res, "bf-previous-owner")
		require.Equal(t, "t-previous", tenantID, "a previous owner's history must not move to the current owner")
		require.Equal(t, "p-previous", partitionID)

		rows, err = o.res.DeliveryEventRepo.GetAllBy(o.owner, map[string]any{"queue_id": "bf-previous-owner"}, 0, 10)
		require.NoError(t, err)
		require.Empty(t, rows)
	})
}

// TestOwnership_BackfillLeavesPreOwnershipRowsUnassigned: when a domain was
// re-owned, tenantless rows from before the current owner registered it
// belong to the earlier owner's time and stay unassigned. Tenantless rows of
// an unverified domain are not adopted either.
func (s *HandlersTestSuite) TestOwnership_BackfillLeavesPreOwnershipRowsUnassigned() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		o := s.setupOwnership(t, dep)

		// The domain was registered just now; this row predates that claim.
		s.legacyDeliveryAt(t, o.res, ownedDomain, "bf-before-claim", "", "", time.Now().Add(-30*24*time.Hour))

		unverified := "unverified.example.com"
		require.NoError(
			t,
			o.res.DomainRepo.Create(o.owner, &models.SendingDomain{Domain: unverified, State: "PENDING_VERIFICATION"}),
		)
		s.legacyDeliveryAt(t, o.res, unverified, "bf-unverified", "", "", time.Time{})

		runTelemetryBackfill(t, o.res)

		tenantID, partitionID := s.deliveryTenancy(t, o.res, "bf-before-claim")
		require.Empty(t, tenantID, "rows from before the current owner's claim stay unassigned")
		require.Empty(t, partitionID)

		tenantID, _ = s.deliveryTenancy(t, o.res, "bf-unverified")
		require.Empty(t, tenantID, "an unverified domain does not adopt tenantless rows")
	})
}

func dmarcReportFor(domain string) string {
	return `<?xml version="1.0" encoding="UTF-8"?>
<feedback>
  <report_metadata>
    <org_name>google.com</org_name>
    <email>noreply-dmarc-support@google.com</email>
    <report_id>own-1</report_id>
    <date_range><begin>1708214400</begin><end>1708300800</end></date_range>
  </report_metadata>
  <policy_published><domain>` + domain + `</domain><p>none</p></policy_published>
  <record>
    <row>
      <source_ip>203.0.113.10</source_ip>
      <count>42</count>
      <policy_evaluated><disposition>none</disposition><dkim>pass</dkim><spf>pass</spf></policy_evaluated>
    </row>
    <identifiers><header_from>` + domain + `</header_from></identifiers>
    <auth_results>
      <dkim><domain>` + domain + `</domain><result>pass</result><selector>s1</selector></dkim>
      <spf><domain>` + domain + `</domain><result>pass</result></spf>
    </auth_results>
  </record>
</feedback>`
}
