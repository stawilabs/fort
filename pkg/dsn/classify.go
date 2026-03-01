package dsn

import "strings"

// Classification categories for DSN (Delivery Status Notification) codes.
const (
	HardBounce = "hard_bounce"
	SoftBounce = "soft_bounce"
	Policy     = "policy"
	Quota      = "quota"
	Unknown    = "unknown"
)

// Classification holds the result of classifying a DSN code.
type Classification struct {
	Class       string
	Retriable   bool
	Description string
}

// Classify maps a DSN code (e.g., "5.1.1") to a classification.
func Classify(dsnCode string) Classification {
	parts := strings.SplitN(dsnCode, ".", 2) //nolint:mnd // DSN format is X.Y.Z
	if len(parts) == 0 {
		return Classification{Class: Unknown, Retriable: false, Description: "unknown DSN format"}
	}

	major := parts[0]

	switch major {
	case "5":
		return classifyPermanent(dsnCode)
	case "4":
		return classifyTransient(dsnCode)
	case "2":
		return Classification{Class: "delivered", Retriable: false, Description: "delivered"}
	default:
		return Classification{Class: Unknown, Retriable: false, Description: "unrecognized DSN class"}
	}
}

func classifyPermanent(code string) Classification {
	switch {
	case strings.HasPrefix(code, "5.1."):
		return Classification{Class: HardBounce, Retriable: false, Description: "bad destination mailbox"}
	case strings.HasPrefix(code, "5.2."):
		return Classification{Class: Quota, Retriable: false, Description: "mailbox full or disabled"}
	case strings.HasPrefix(code, "5.3."):
		return Classification{Class: HardBounce, Retriable: false, Description: "bad destination system"}
	case strings.HasPrefix(code, "5.4."):
		return Classification{Class: HardBounce, Retriable: false, Description: "routing failure"}
	case strings.HasPrefix(code, "5.5."):
		return Classification{Class: Policy, Retriable: false, Description: "protocol error"}
	case strings.HasPrefix(code, "5.6."):
		return Classification{Class: Policy, Retriable: false, Description: "content rejected"}
	case strings.HasPrefix(code, "5.7."):
		return Classification{Class: Policy, Retriable: false, Description: "security/policy rejection"}
	default:
		return Classification{Class: HardBounce, Retriable: false, Description: "permanent failure"}
	}
}

func classifyTransient(code string) Classification {
	switch {
	case strings.HasPrefix(code, "4.2."):
		return Classification{Class: Quota, Retriable: true, Description: "mailbox full (transient)"}
	case strings.HasPrefix(code, "4.4."):
		return Classification{Class: SoftBounce, Retriable: true, Description: "connection failed"}
	case strings.HasPrefix(code, "4.7."):
		return Classification{Class: Policy, Retriable: true, Description: "rate limited or greylisted"}
	default:
		return Classification{Class: SoftBounce, Retriable: true, Description: "transient failure"}
	}
}
