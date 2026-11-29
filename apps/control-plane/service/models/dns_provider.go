package models

import "github.com/pitabwire/frame/v3/data"

// DNSProvider stores configuration for a DNS management provider.
type DNSProvider struct {
	data.BaseModel
	ProviderType string       `gorm:"type:varchar(30);not null"` // cloudflare, route53, manual
	Name         string       `gorm:"type:varchar(255);not null"`
	Credentials  data.JSONMap `gorm:"type:jsonb"`
	Zones        data.JSONMap `gorm:"type:jsonb"`
	State        string       `gorm:"type:varchar(20);not null;default:'ACTIVE'"`
}

func (DNSProvider) TableName() string { return "dns_providers" }
