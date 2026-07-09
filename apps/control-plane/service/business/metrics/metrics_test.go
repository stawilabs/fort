package metrics_test

import (
	"context"
	"testing"

	"github.com/pitabwire/frame/v2/security"
	"github.com/stretchr/testify/require"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	sdkmetric "go.opentelemetry.io/otel/sdk/metric"
	"go.opentelemetry.io/otel/sdk/metric/metricdata"

	"github.com/stawilabs/fort/apps/control-plane/service/business/metrics"
)

func dataPointAttrSets(aggregation metricdata.Aggregation) []attribute.Set {
	var out []attribute.Set
	switch d := aggregation.(type) {
	case metricdata.Sum[int64]:
		for _, dp := range d.DataPoints {
			out = append(out, dp.Attributes)
		}
	case metricdata.Gauge[float64]:
		for _, dp := range d.DataPoints {
			out = append(out, dp.Attributes)
		}
	}
	return out
}

func metricAttrSets(rm metricdata.ResourceMetrics, name string) []attribute.Set {
	var out []attribute.Set
	for _, sm := range rm.ScopeMetrics {
		for _, m := range sm.Metrics {
			if m.Name == name {
				out = append(out, dataPointAttrSets(m.Data)...)
			}
		}
	}
	return out
}

func requireAttr(t *testing.T, set attribute.Set, key, want string) {
	t.Helper()
	v, ok := set.Value(attribute.Key(key))
	require.True(t, ok, "attribute %q must be present", key)
	require.Equal(t, want, v.AsString(), "attribute %q", key)
}

// Fort business instruments must transparently carry tenant_id and
// partition_id from the context claims alongside their business attributes.
func TestFortMetricsTenantScoped(t *testing.T) {
	reader := sdkmetric.NewManualReader()
	provider := sdkmetric.NewMeterProvider(sdkmetric.WithReader(reader))
	prev := otel.GetMeterProvider()
	otel.SetMeterProvider(provider)
	t.Cleanup(func() { otel.SetMeterProvider(prev) })

	claims := &security.AuthenticationClaims{TenantID: "tenant-x", PartitionID: "part-y"}
	claims.Subject = "user-tenant-x"
	ctx := claims.ClaimsToContext(context.Background())

	metrics.DomainsVerified.Add(ctx, 1)
	metrics.DKIMRotations.Add(ctx, 1)
	metrics.DeliveryEvents.Add(ctx, 1, attribute.String("event_type", "bounced"))
	metrics.Complaints.Add(ctx, 1)
	metrics.PolicyDecisions.Add(ctx, 1, attribute.String("decision", "pause_domain"))
	metrics.ReputationScore.Record(ctx, 87.5, attribute.String("domain", "example.org"))

	var rm metricdata.ResourceMetrics
	require.NoError(t, reader.Collect(context.Background(), &rm))

	for _, name := range []string{
		"fort_domains_verified_total",
		"fort_dkim_rotations_total",
		"fort_delivery_events_total",
		"fort_complaints_total",
		"fort_policy_decisions_total",
		"fort_reputation_score",
	} {
		sets := metricAttrSets(rm, name)
		require.Len(t, sets, 1, "%s must have exactly one datapoint", name)
		requireAttr(t, sets[0], "tenant_id", "tenant-x")
		requireAttr(t, sets[0], "partition_id", "part-y")
	}

	requireAttr(t, metricAttrSets(rm, "fort_delivery_events_total")[0], "event_type", "bounced")
	requireAttr(t, metricAttrSets(rm, "fort_policy_decisions_total")[0], "decision", "pause_domain")
	requireAttr(t, metricAttrSets(rm, "fort_reputation_score")[0], "domain", "example.org")
}
