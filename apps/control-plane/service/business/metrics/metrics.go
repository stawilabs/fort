// Package metrics defines the tenant-scoped business instruments for the
// fort control plane. Instruments are created through frame's
// telemetry.BusinessMetrics factory, so every measurement transparently
// carries tenant_id and partition_id when the context holds security claims,
// while system paths simply record without tenant attributes.
package metrics

import "github.com/pitabwire/frame/v2/telemetry"

var businessMetrics = telemetry.NewBusinessMetrics("fort-control-plane")

var (
	// DomainsVerified counts sending domains that completed DNS verification
	// and transitioned to the active state.
	DomainsVerified = businessMetrics.Counter(
		"fort_domains_verified_total",
		"Sending domains that completed verification and became active",
	)

	// DKIMRotations counts DKIM key rotations that were successfully started.
	DKIMRotations = businessMetrics.Counter(
		"fort_dkim_rotations_total",
		"DKIM key rotations successfully started",
	)

	// DeliveryEvents counts MTA delivery events ingested, labelled by
	// event_type (sent, deferred, bounced, expired).
	DeliveryEvents = businessMetrics.Counter(
		"fort_delivery_events_total",
		"MTA delivery events ingested",
	)

	// Complaints counts ISP feedback-loop complaint events ingested.
	Complaints = businessMetrics.Counter(
		"fort_complaints_total",
		"ISP feedback-loop complaints ingested",
	)

	// PolicyDecisions counts recorded policy decisions, labelled by decision
	// (the executed action type).
	PolicyDecisions = businessMetrics.Counter(
		"fort_policy_decisions_total",
		"Policy decisions recorded",
	)

	// ReputationScore reports the most recently computed reputation score
	// (0-100) per registered sending domain. Domains are bounded: only
	// explicitly registered sending domains are scored.
	ReputationScore = businessMetrics.FloatGauge(
		"fort_reputation_score",
		"Latest computed reputation score per sending domain",
	)
)
