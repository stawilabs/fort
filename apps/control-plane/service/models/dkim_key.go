package models

import (
	"time"

	"github.com/pitabwire/frame/v3/data"
)

// DKIMKey represents a DKIM signing key for a domain.
//
// State machine: GENERATED -> PROPAGATING -> ACTIVE -> RETIRING -> RETIRED
//
//	GENERATED -> REVOKED (emergency)
type DKIMKey struct {
	data.BaseModel
	DomainID          string `gorm:"type:varchar(50);not null;index;index:idx_dkim_keys_domain,priority:1,where:deleted_at IS NULL"`
	Selector          string `gorm:"type:varchar(63);not null;uniqueIndex:idx_domain_selector;uniqueIndex:idx_dkim_keys_selector,where:deleted_at IS NULL"`
	Algorithm         string `gorm:"type:varchar(10);not null;default:'rsa'"`
	KeySize           int    `gorm:"default:2048"`
	PublicKey         string `gorm:"type:text;not null"`
	PrivateKeyRef     string `gorm:"type:varchar(255);not null"`
	State             string `gorm:"type:varchar(20);not null;default:'GENERATED';index:idx_dkim_keys_domain,priority:2,where:deleted_at IS NULL"`
	DNSPublishedAt    *time.Time
	DNSVerifiedAt     *time.Time
	ActivatedAt       *time.Time
	RetirementStarted *time.Time
	RetiredAt         *time.Time
}

func (DKIMKey) TableName() string { return "dkim_keys" }

func (dk DKIMKey) IsActive() bool { return dk.State == StateActive }
