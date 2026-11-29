package models

import "github.com/pitabwire/frame/v3/data"

// Tenant represents an organization using the email deliverability platform.
type Tenant struct {
	data.BaseModel
	Name       string       `gorm:"type:varchar(255);not null"`
	State      string       `gorm:"type:varchar(20);not null;default:'ACTIVE'"`
	Plan       string       `gorm:"type:varchar(50)"`
	Properties data.JSONMap `gorm:"type:jsonb;default:'{}'"`
}

func (Tenant) TableName() string { return "tenants" }
