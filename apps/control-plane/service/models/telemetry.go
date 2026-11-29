package models

import (
	"time"

	"github.com/pitabwire/frame/v3/data"
)

// DeliveryEvent is a raw telemetry record from MTA agents.
type DeliveryEvent struct {
	data.BaseModel
	MTANodeID       string    `gorm:"type:varchar(50);not null"            json:"mta_node_id"`
	QueueID         string    `gorm:"type:varchar(100);not null"           json:"queue_id"`
	SenderDomain    string    `gorm:"type:varchar(255);not null"           json:"sender_domain"`
	RecipientDomain string    `gorm:"type:varchar(255);not null"           json:"recipient_domain"`
	IP              string    `gorm:"type:varchar(45);not null;default:''" json:"ip"`
	PoolID          string    `gorm:"type:varchar(50);not null;default:''" json:"pool_id"`
	Status          string    `gorm:"type:varchar(20);not null"            json:"status"` // sent, deferred, bounced, expired
	DSNCode         string    `gorm:"type:varchar(20);not null;default:''" json:"dsn_code"`
	DSNClass        string    `gorm:"type:varchar(20);not null;default:''" json:"dsn_class"`
	ResponseText    string    `gorm:"type:text;not null;default:''"        json:"response_text"`
	Timestamp       time.Time `gorm:"not null;default:now()"               json:"timestamp"`
}

func (DeliveryEvent) TableName() string { return "delivery_events" }

// ComplaintEvent records a user complaint from FBL.
type ComplaintEvent struct {
	data.BaseModel
	SenderDomain string    `gorm:"type:varchar(255);not null"                json:"sender_domain"`
	RecipientIP  string    `gorm:"type:varchar(45);not null;default:''"      json:"recipient_ip"`
	ISP          string    `gorm:"type:varchar(100);not null;default:''"     json:"isp"`
	FeedbackType string    `gorm:"type:varchar(50);not null;default:'abuse'" json:"feedback_type"`
	SourceIP     string    `gorm:"type:varchar(45);not null;default:''"      json:"source_ip"`
	Timestamp    time.Time `gorm:"not null;default:now()"                    json:"timestamp"`
}

func (ComplaintEvent) TableName() string { return "complaint_events" }

// DMARCRecord stores a parsed DMARC aggregate report row.
type DMARCRecord struct {
	data.BaseModel
	ReportID     string    `gorm:"type:varchar(255);not null"            json:"report_id"`
	OrgName      string    `gorm:"type:varchar(255);not null;default:''" json:"org_name"`
	Domain       string    `gorm:"type:varchar(255);not null"            json:"domain"`
	SourceIP     string    `gorm:"type:varchar(45);not null"             json:"source_ip"`
	Count        int       `gorm:"type:integer;not null;default:0"       json:"count"`
	Disposition  string    `gorm:"type:varchar(50);not null;default:''"  json:"disposition"`
	DKIMResult   string    `gorm:"type:varchar(20);not null;default:''"  json:"dkim_result"`
	SPFResult    string    `gorm:"type:varchar(20);not null;default:''"  json:"spf_result"`
	DKIMDomain   string    `gorm:"type:varchar(255);not null;default:''" json:"dkim_domain"`
	DKIMSelector string    `gorm:"type:varchar(100);not null;default:''" json:"dkim_selector"`
	SPFDomain    string    `gorm:"type:varchar(255);not null;default:''" json:"spf_domain"`
	ReportStart  time.Time `gorm:"not null"                              json:"report_start"`
	ReportEnd    time.Time `gorm:"not null"                              json:"report_end"`
	ReceivedAt   time.Time `gorm:"not null;default:now()"                json:"received_at"`
}

func (DMARCRecord) TableName() string { return "dmarc_records" }

// ReputationSnapshot is a point-in-time reputation measurement.
type ReputationSnapshot struct {
	data.BaseModel
	Domain        string    `gorm:"type:varchar(255);not null"                  json:"domain"`
	IP            string    `gorm:"type:varchar(45);not null;default:''"        json:"ip"`
	ISP           string    `gorm:"type:varchar(100);not null;default:''"       json:"isp"`
	Score         float64   `gorm:"type:double precision;not null;default:0"    json:"score"`
	Band          string    `gorm:"type:varchar(20);not null;default:'unknown'" json:"band"`
	BounceRate    float64   `gorm:"type:double precision;not null;default:0"    json:"bounce_rate"`
	DeferralRate  float64   `gorm:"type:double precision;not null;default:0"    json:"deferral_rate"`
	ComplaintRate float64   `gorm:"type:double precision;not null;default:0"    json:"complaint_rate"`
	DKIMPassRate  float64   `gorm:"type:double precision;not null;default:0"    json:"dkim_pass_rate"`
	SPFPassRate   float64   `gorm:"type:double precision;not null;default:0"    json:"spf_pass_rate"`
	BlocklistHits int       `gorm:"type:integer;not null;default:0"             json:"blocklist_hits"`
	ComputedAt    time.Time `gorm:"not null;default:now()"                      json:"computed_at"`
}

func (ReputationSnapshot) TableName() string { return "reputation_snapshots" }

// PolicyDecision logs when a policy fires.
type PolicyDecision struct {
	data.BaseModel
	PolicyID   string    `gorm:"type:varchar(50);not null"             json:"policy_id"`
	PolicyName string    `gorm:"type:varchar(255);not null;default:''" json:"policy_name"`
	Domain     string    `gorm:"type:varchar(255);not null"            json:"domain"`
	Action     string    `gorm:"type:varchar(100);not null"            json:"action"`
	Signals    string    `gorm:"type:text;not null;default:'{}'"       json:"signals"` // JSON string of the signal context
	FiredAt    time.Time `gorm:"not null;default:now()"                json:"fired_at"`
}

func (PolicyDecision) TableName() string { return "policy_decisions" }
