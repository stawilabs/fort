package config

import (
	"github.com/pitabwire/frame/config"
)

// Config holds all configuration for the control-plane service.
type Config struct {
	config.ConfigurationDefault

	// Queue names and URIs for NATS JetStream
	QueueDeliveryEventsName string `env:"QUEUE_DELIVERY_EVENTS_NAME" envDefault:"signals.delivery"`
	QueueDeliveryEventsURI  string `env:"QUEUE_DELIVERY_EVENTS_URI" envDefault:"mem://signals.delivery"`

	QueueDMARCSignalsName string `env:"QUEUE_DMARC_SIGNALS_NAME" envDefault:"signals.dmarc"`
	QueueDMARCSignalsURI  string `env:"QUEUE_DMARC_SIGNALS_URI" envDefault:"mem://signals.dmarc"`

	QueueComplaintSignalsName string `env:"QUEUE_COMPLAINT_SIGNALS_NAME" envDefault:"signals.complaint"`
	QueueComplaintSignalsURI  string `env:"QUEUE_COMPLAINT_SIGNALS_URI" envDefault:"mem://signals.complaint"`

	QueueReputationSignalsName string `env:"QUEUE_REPUTATION_SIGNALS_NAME" envDefault:"signals.reputation"`
	QueueReputationSignalsURI  string `env:"QUEUE_REPUTATION_SIGNALS_URI" envDefault:"mem://signals.reputation"`

	// DNS configuration
	DNSZone string `env:"DNS_ZONE" envDefault:""` // Primary DNS zone (e.g., "example.com"). Required for Cloudflare adapter.

	// Cloudflare DNS adapter
	CloudflareAPIToken string `env:"CLOUDFLARE_API_TOKEN" envDefault:""`

	// Google Postmaster Tools
	GooglePostmasterClientID     string `env:"GOOGLE_POSTMASTER_CLIENT_ID" envDefault:""`
	GooglePostmasterClientSecret string `env:"GOOGLE_POSTMASTER_CLIENT_SECRET" envDefault:""`

	// Security
	AllowInsecure bool   `env:"ALLOW_INSECURE" envDefault:"false"` // Allow running without authentication (dev only)
	WebhookSecret string `env:"WEBHOOK_SECRET" envDefault:""`      // HMAC secret for webhook authentication

	// Operational
	BlocklistCheckIntervalMin int `env:"BLOCKLIST_CHECK_INTERVAL_MIN" envDefault:"60"`
	PostmasterPollIntervalMin int `env:"POSTMASTER_POLL_INTERVAL_MIN" envDefault:"360"`
}
