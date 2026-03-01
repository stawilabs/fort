package models

import (
	"time"

	"github.com/pitabwire/frame/data"
)

// MTANode represents a registered MTA agent (Postfix, Haraka, etc.).
type MTANode struct {
	data.BaseModel
	NodeType  string       `gorm:"type:varchar(20);not null"` // postfix, haraka, powermta
	Hostname  string       `gorm:"type:varchar(255);not null;uniqueIndex"`
	AgentPort int          `gorm:"default:10025"`
	State     string       `gorm:"type:varchar(20);not null;default:'ACTIVE'"`
	LastSeen  *time.Time
	Extras    data.JSONMap `gorm:"type:jsonb;default:'{}'"`
}

func (MTANode) TableName() string { return "mta_nodes" }
