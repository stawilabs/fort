package config

import (
	"time"

	"github.com/pitabwire/frame/v3/config"
)

const defaultListenerIdleTimeout = 30 * time.Second

// Config holds all configuration for the Postfix agent sidecar.
type Config struct {
	config.ConfigurationDefault

	// ControlPlaneURI is the Connect RPC endpoint for the control plane.
	ControlPlaneURI                   string `env:"CONTROL_PLANE_URI"                      envDefault:"http://localhost:7000"`
	ControlPlaneWorkloadAPITargetPath string `env:"CONTROL_PLANE_WORKLOAD_API_TARGET_PATH" envDefault:"/ns/stawi-email/sa/stawi-email-control-plane"`
	NodeType                          string `env:"NODE_TYPE"                              envDefault:"postfix"`
	NodeHostname                      string `env:"NODE_HOSTNAME"                          envDefault:""`

	// PolicyServerPort is the TCP port for the Postfix policy delegation protocol.
	PolicyServerPort int `env:"POLICY_SERVER_PORT" envDefault:"10025"`

	// TransportMapPort is the TCP port for the Postfix transport map TCP table.
	TransportMapPort int `env:"TRANSPORT_MAP_PORT" envDefault:"10026"`

	// MailLogPath is the path to the mail log file to tail for delivery events.
	MailLogPath string `env:"MAIL_LOG_PATH" envDefault:"/var/log/mail.log"`

	// MailEventSpoolDir stores undelivered telemetry batches for retry.
	MailEventSpoolDir string `env:"MAIL_EVENT_SPOOL_DIR" envDefault:"/var/lib/stawi-agent/spool"`

	// ListenerIdleTimeoutSeconds bounds idle TCP sessions.
	ListenerIdleTimeoutSeconds int `env:"LISTENER_IDLE_TIMEOUT_SECONDS" envDefault:"30"`

	// MaxConcurrentConnections bounds concurrent local TCP sessions.
	MaxConcurrentConnections int `env:"MAX_CONCURRENT_CONNECTIONS" envDefault:"512"`
}

func (c Config) ListenerIdleTimeout() time.Duration {
	if c.ListenerIdleTimeoutSeconds <= 0 {
		return defaultListenerIdleTimeout
	}
	return time.Duration(c.ListenerIdleTimeoutSeconds) * time.Second
}
