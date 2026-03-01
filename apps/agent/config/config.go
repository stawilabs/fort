package config

import (
	"github.com/pitabwire/frame/config"
)

// Config holds all configuration for the Postfix agent sidecar.
type Config struct {
	config.ConfigurationDefault

	// ControlPlaneURI is the Connect RPC endpoint for the control plane.
	ControlPlaneURI string `env:"CONTROL_PLANE_URI" envDefault:"http://localhost:7000"`

	// PolicyServerPort is the TCP port for the Postfix policy delegation protocol.
	PolicyServerPort int `env:"POLICY_SERVER_PORT" envDefault:"10025"`

	// TransportMapPort is the TCP port for the Postfix transport map TCP table.
	TransportMapPort int `env:"TRANSPORT_MAP_PORT" envDefault:"10026"`

	// MailLogPath is the path to the mail log file to tail for delivery events.
	MailLogPath string `env:"MAIL_LOG_PATH" envDefault:"/var/log/mail.log"`
}
