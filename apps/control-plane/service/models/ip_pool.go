package models

import "github.com/pitabwire/frame/v3/data"

// IPPool groups IP addresses by purpose (transactional, marketing, warmup).
type IPPool struct {
	data.BaseModel
	Name       string       `gorm:"type:varchar(255);not null;uniqueIndex:idx_ip_pools_name,where:deleted_at IS NULL"`
	Purpose    string       `gorm:"type:varchar(50)"` // transactional, marketing, warmup
	State      string       `gorm:"type:varchar(20);not null;default:'ACTIVE'"`
	Properties data.JSONMap `gorm:"type:jsonb;default:'{}'"`
}

func (IPPool) TableName() string { return "ip_pools" }
