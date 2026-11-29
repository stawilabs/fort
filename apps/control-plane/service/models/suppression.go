package models

import "github.com/pitabwire/frame/v3/data"

// Suppression tracks email addresses that should not receive mail.
type Suppression struct {
	data.BaseModel
	Email    string `gorm:"type:varchar(255);not null;uniqueIndex:idx_tenant_email;index:idx_suppressions_email,where:deleted_at IS NULL"`
	Reason   string `gorm:"type:varchar(50);not null"` // bounce, complaint, manual, policy
	Source   string `gorm:"type:varchar(50)"`          // fbl, dmarc, manual, policy
	SourceID string `gorm:"type:varchar(50)"`
}

func (Suppression) TableName() string { return "suppressions" }
