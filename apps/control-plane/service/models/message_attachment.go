package models

import "github.com/pitabwire/frame/v3/data"

type MessageAttachment struct {
	data.BaseModel
	MessageID   string `gorm:"type:varchar(50);not null;index;index:idx_message_attachments_message,where:deleted_at IS NULL"`
	FileName    string `gorm:"type:varchar(255);not null;default:''"`
	ContentType string `gorm:"type:varchar(255);not null;default:'application/octet-stream'"`
	ContentID   string `gorm:"type:varchar(255);not null;default:''"`
	Disposition string `gorm:"type:varchar(50);not null;default:'attachment'"`
	Inline      bool   `gorm:"not null;default:false"`
	SizeBytes   int64  `gorm:"not null;default:0"`
	MediaID     string `gorm:"type:varchar(255);not null;default:''"`
	ContentURI  string `gorm:"type:text;not null;default:''"`
}

func (MessageAttachment) TableName() string { return "message_attachments" }
