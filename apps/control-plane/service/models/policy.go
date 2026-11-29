package models

import (
	"time"

	"github.com/pitabwire/frame/v3/data"
)

// Policy defines an automated deliverability rule.
type Policy struct {
	data.BaseModel
	Name            string       `gorm:"type:varchar(255);not null"`
	Priority        int          `gorm:"not null;default:100"`
	Enabled         bool         `gorm:"not null;default:true"`
	Conditions      data.JSONMap `gorm:"type:jsonb;not null"`
	Actions         data.JSONMap `gorm:"type:jsonb;not null"`
	CooldownSeconds int          `gorm:"default:300"`
	LastFired       *time.Time
}

func (Policy) TableName() string { return "policies" }
