package config

import (
	"fmt"
	"strings"

	"github.com/pitabwire/frame/v3/config"
)

// Config holds all configuration for the control-plane service.
type Config struct {
	config.ConfigurationDefault

	// Queue names and URIs for NATS JetStream
	QueueDeliveryEventsName string `env:"QUEUE_DELIVERY_EVENTS_NAME" envDefault:"signals.delivery"`
	QueueDeliveryEventsURI  string `env:"QUEUE_DELIVERY_EVENTS_URI"  envDefault:"mem://signals.delivery"`

	QueueDMARCSignalsName string `env:"QUEUE_DMARC_SIGNALS_NAME" envDefault:"signals.dmarc"`
	QueueDMARCSignalsURI  string `env:"QUEUE_DMARC_SIGNALS_URI"  envDefault:"mem://signals.dmarc"`

	QueueComplaintSignalsName string `env:"QUEUE_COMPLAINT_SIGNALS_NAME" envDefault:"signals.complaint"`
	QueueComplaintSignalsURI  string `env:"QUEUE_COMPLAINT_SIGNALS_URI"  envDefault:"mem://signals.complaint"`

	QueueReputationSignalsName string `env:"QUEUE_REPUTATION_SIGNALS_NAME" envDefault:"signals.reputation"`
	QueueReputationSignalsURI  string `env:"QUEUE_REPUTATION_SIGNALS_URI"  envDefault:"mem://signals.reputation"`

	// DNS configuration
	DNSZone string `env:"DNS_ZONE" envDefault:""` // Primary DNS zone (e.g., "example.com"). Required for Cloudflare adapter.

	// Cloudflare DNS adapter
	CloudflareAPIToken string `env:"CLOUDFLARE_API_TOKEN" envDefault:""`

	// Google Postmaster Tools
	GooglePostmasterClientID     string `env:"GOOGLE_POSTMASTER_CLIENT_ID"     envDefault:""`
	GooglePostmasterClientSecret string `env:"GOOGLE_POSTMASTER_CLIENT_SECRET" envDefault:""`

	// Security
	// AgentServiceNames lists the service_name claims allowed to call
	// AgentService; AgentProfileIDs, when set, also pins the agents' profiles.
	AgentServiceNames []string `env:"AGENT_SERVICE_NAMES" envDefault:"stawi-email-agent" envSeparator:","`
	AgentProfileIDs   []string `env:"AGENT_PROFILE_IDS"                                  envSeparator:","`

	AllowInsecure    bool   `env:"ALLOW_INSECURE"     envDefault:"false"` // Allow running without authentication (dev only)
	WebhookSecret    string `env:"WEBHOOK_SECRET"     envDefault:""`      // HMAC secret for webhook authentication
	MailIngressToken string `env:"MAIL_INGRESS_TOKEN" envDefault:""`      // Shared token for MTA/mail ingest REST endpoints

	// Operational
	BlocklistCheckIntervalMin int   `env:"BLOCKLIST_CHECK_INTERVAL_MIN" envDefault:"60"`
	PostmasterPollIntervalMin int   `env:"POSTMASTER_POLL_INTERVAL_MIN" envDefault:"360"`
	MaxMessageBytes           int64 `env:"MAX_MESSAGE_BYTES"            envDefault:"26214400"`

	// Files service integration for raw message and attachment storage.
	FilesServiceURI                   string `env:"FILES_SERVICE_URI"                      envDefault:""`
	FilesServiceWorkloadAPITargetPath string `env:"FILES_SERVICE_WORKLOAD_API_TARGET_PATH" envDefault:"/ns/files/sa/files"`

	// SMTP relay used for outbound submission APIs.
	SMTPRelayAddress  string `env:"SMTP_RELAY_ADDRESS"  envDefault:""`
	SMTPRelayUsername string `env:"SMTP_RELAY_USERNAME" envDefault:""`
	SMTPRelayPassword string `env:"SMTP_RELAY_PASSWORD" envDefault:""`
}

// ValidateProductionReadiness rejects development-only defaults for real traffic.
func (c Config) ValidateProductionReadiness() error {
	var failures []string

	if c.AllowInsecure {
		failures = append(failures, "ALLOW_INSECURE must be false")
	}
	if c.CloudflareAPIToken == "" {
		failures = append(failures, "CLOUDFLARE_API_TOKEN is required")
	}
	if strings.TrimSpace(c.DNSZone) == "" {
		failures = append(failures, "DNS_ZONE is required")
	}
	if strings.TrimSpace(c.WebhookSecret) == "" {
		failures = append(failures, "WEBHOOK_SECRET is required")
	}

	queueURIs := map[string]string{
		"QUEUE_DELIVERY_EVENTS_URI":    c.QueueDeliveryEventsURI,
		"QUEUE_DMARC_SIGNALS_URI":      c.QueueDMARCSignalsURI,
		"QUEUE_COMPLAINT_SIGNALS_URI":  c.QueueComplaintSignalsURI,
		"QUEUE_REPUTATION_SIGNALS_URI": c.QueueReputationSignalsURI,
	}
	for name, value := range queueURIs {
		if strings.HasPrefix(strings.TrimSpace(value), "mem://") {
			failures = append(failures, fmt.Sprintf("%s must not use mem:// in production", name))
		}
	}

	if len(failures) == 0 {
		return nil
	}

	return fmt.Errorf("production readiness validation failed: %s", strings.Join(failures, "; "))
}
