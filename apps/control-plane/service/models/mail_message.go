package models

import "github.com/pitabwire/frame/v3/data"

type MailMessage struct {
	data.BaseModel
	Direction          string `gorm:"type:varchar(20);not null;index"`
	MessageID          string `gorm:"type:varchar(255);default:'';index"`
	ContentHash        string `gorm:"type:varchar(64);not null"`
	EnvelopeFrom       string `gorm:"type:varchar(255);default:''"`
	EnvelopeRecipients string `gorm:"type:text;not null;default:'[]'"`
	HeaderFrom         string `gorm:"type:varchar(255);default:''"`
	HeaderTo           string `gorm:"type:text;not null;default:'[]'"`
	Subject            string `gorm:"type:text;default:''"`
	RawMediaID         string `gorm:"type:varchar(255);not null;default:''"`
	RawContentURI      string `gorm:"type:text;not null;default:''"`
	Status             string `gorm:"type:varchar(30);not null;default:'STORED';index"`
	LastError          string `gorm:"type:text;not null;default:''"`
}

func (MailMessage) TableName() string { return "mail_messages" }
