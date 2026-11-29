package models

import "github.com/pitabwire/frame/v3/data"

// WarmupPlan tracks IP warmup progression.
type WarmupPlan struct {
	data.BaseModel
	PoolID     string       `gorm:"type:varchar(50);not null;index;index:idx_warmup_plans_pool,priority:1,where:deleted_at IS NULL"`
	DomainID   string       `gorm:"type:varchar(50);index"`
	Schedule   data.JSONMap `gorm:"type:jsonb;not null"`
	CurrentDay int          `gorm:"default:0"`
	State      string       `gorm:"type:varchar(20);not null;default:'NEW';index:idx_warmup_plans_pool,priority:2,where:deleted_at IS NULL"`
}

func (WarmupPlan) TableName() string { return "warmup_plans" }
