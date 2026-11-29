package models

import "github.com/pitabwire/frame/v3/data"

// IPAddress represents a single IP in a pool with warmup tracking.
type IPAddress struct {
	data.BaseModel
	PoolID      string `gorm:"type:varchar(50);not null;index;index:idx_ip_addresses_pool,where:deleted_at IS NULL"`
	IP          string `gorm:"type:varchar(45);not null;uniqueIndex"`
	PTRRecord   string `gorm:"type:varchar(255)"`
	State       string `gorm:"type:varchar(20);not null;default:'ACTIVE'"`
	WarmupState string `gorm:"type:varchar(20);default:'NEW'"`
	WarmupDay   int    `gorm:"default:0"`
}

func (IPAddress) TableName() string { return "ip_addresses" }
