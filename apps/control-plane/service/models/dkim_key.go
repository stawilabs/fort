package models

import (
	"time"

	"github.com/pitabwire/frame/data"
)

// DKIMKey represents a DKIM signing key for a domain.
//
// State machine: GENERATED -> PROPAGATING -> ACTIVE -> RETIRING -> RETIRED
//
//	GENERATED -> REVOKED (emergency)
type DKIMKey struct {
	data.BaseModel
	DomainID          string     `gorm:"type:varchar(50);not null;index"`
	Selector          string     `gorm:"type:varchar(63);not null;uniqueIndex:idx_domain_selector"`
	Algorithm         string     `gorm:"type:varchar(10);not null;default:'rsa'"`
	KeySize           int        `gorm:"default:2048"`
	PublicKey         string     `gorm:"type:text;not null"`
	PrivateKeyRef     string     `gorm:"type:varchar(255);not null"`
	State             string     `gorm:"type:varchar(20);not null;default:'GENERATED'"`
	DNSPublishedAt    *time.Time
	DNSVerifiedAt     *time.Time
	ActivatedAt       *time.Time
	RetirementStarted *time.Time
	RetiredAt         *time.Time
}

func (DKIMKey) TableName() string { return "dkim_keys" }

func (dk *DKIMKey) IsActive() bool { return dk.State == "ACTIVE" }
