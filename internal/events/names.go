package events

// Event name constants used throughout the system.
const (
	ReputationUpdated    = "reputation.updated"
	DomainStateChanged   = "domain.state_changed"
	DKIMRotationNeeded   = "dkim.rotation_needed"
	DNSPublishFailed     = "domain.dns_publish_failed"
	PolicyActionFired    = "policy.action.fired"
	WarmupDayAdvanced    = "warmup.day_advanced"
	AlertFired           = "alert.fired"
)

// ReputationUpdatedPayload is emitted when a reputation score changes.
type ReputationUpdatedPayload struct {
	TenantID string  `json:"tenant_id"`
	Domain   string  `json:"domain"`
	IP       string  `json:"ip"`
	ISP      string  `json:"isp"`
	OldScore float64 `json:"old_score"`
	NewScore float64 `json:"new_score"`
	Band     string  `json:"band"`
}

// DomainStateChangedPayload is emitted when a domain changes state.
type DomainStateChangedPayload struct {
	TenantID string `json:"tenant_id"`
	DomainID string `json:"domain_id"`
	Domain   string `json:"domain"`
	OldState string `json:"old_state"`
	NewState string `json:"new_state"`
	Reason   string `json:"reason"`
}

// DKIMRotationNeededPayload is emitted when a DKIM key needs rotation.
type DKIMRotationNeededPayload struct {
	TenantID string `json:"tenant_id"`
	DomainID string `json:"domain_id"`
	Domain   string `json:"domain"`
	Selector string `json:"selector"`
	Reason   string `json:"reason"`
}

// PolicyActionFiredPayload is emitted when a policy action is executed.
type PolicyActionFiredPayload struct {
	TenantID   string `json:"tenant_id"`
	Domain     string `json:"domain"`
	PolicyID   string `json:"policy_id"`
	PolicyName string `json:"policy_name"`
	ActionType string `json:"action_type"`
}

// WarmupDayAdvancedPayload is emitted when a warmup plan advances.
type WarmupDayAdvancedPayload struct {
	PlanID     string `json:"plan_id"`
	PoolID     string `json:"pool_id"`
	IP         string `json:"ip"`
	CurrentDay int    `json:"current_day"`
}
