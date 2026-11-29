package models

import (
	"time"

	"github.com/pitabwire/frame/v3/data"
)

// SendingDomain represents a domain configured for sending email.
//
// State machine:
//
//	CREATED -> PENDING_VERIFICATION -> ACTIVE -> SUSPENDED
//	                 |                              |
//	                 +-> VERIFICATION_FAILED        +-> ACTIVE (on resolve)
type SendingDomain struct {
	data.BaseModel
	Domain          string `gorm:"type:varchar(255);not null;uniqueIndex:idx_tenant_domain;uniqueIndex:idx_sending_domains_domain,where:deleted_at IS NULL"`
	State           string `gorm:"type:varchar(30);not null;default:'CREATED'"`
	SPFRecord       string `gorm:"type:text"`
	SPFLookupCount  int
	SPFVerifiedAt   *time.Time
	DMARCPolicy     string `gorm:"type:varchar(20);default:'none'"`
	DMARCPct        int    `gorm:"default:100"`
	DMARCRUA        string `gorm:"type:varchar(255)"`
	DMARCVerifiedAt *time.Time
	Properties      data.JSONMap `gorm:"type:jsonb;default:'{}'"`
}

func (SendingDomain) TableName() string { return "sending_domains" }

// StateActive is the canonical ACTIVE lifecycle state shared by
// domains, IPs, nodes and DKIM keys.
const StateActive = "ACTIVE"

func (sd SendingDomain) IsActive() bool    { return sd.State == StateActive }
func (sd SendingDomain) IsSuspended() bool { return sd.State == "SUSPENDED" }
