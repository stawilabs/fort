package models

import "github.com/pitabwire/frame/data"

// WarmupPlan tracks IP warmup progression.
type WarmupPlan struct {
	data.BaseModel
	PoolID     string       `gorm:"type:varchar(50);not null;index"`
	DomainID   string       `gorm:"type:varchar(50);index"`
	Schedule   data.JSONMap `gorm:"type:jsonb;not null"`
	CurrentDay int          `gorm:"default:0"`
	State      string       `gorm:"type:varchar(20);not null;default:'ACTIVE'"`
}

func (WarmupPlan) TableName() string { return "warmup_plans" }
