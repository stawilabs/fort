package postmaster

import (
	"context"
	"fmt"

	"golang.org/x/oauth2/google"
	"google.golang.org/api/gmailpostmastertools/v1"
	"google.golang.org/api/option"
)

// Client wraps the Google Postmaster Tools API v1.
type Client struct {
	svc *gmailpostmastertools.Service
}

// NewClient creates a Google Postmaster Tools client using service account credentials.
func NewClient(ctx context.Context, credentialsJSON []byte) (*Client, error) {
	creds, err := google.CredentialsFromJSON(ctx, credentialsJSON,
		gmailpostmastertools.PostmasterReadonlyScope)
	if err != nil {
		return nil, fmt.Errorf("parsing credentials: %w", err)
	}

	svc, err := gmailpostmastertools.NewService(ctx, option.WithCredentials(creds))
	if err != nil {
		return nil, fmt.Errorf("creating postmaster service: %w", err)
	}

	return &Client{svc: svc}, nil
}

// DomainReputation holds reputation data from Google Postmaster.
type DomainReputation struct {
	Domain               string
	UserReportedSpamRate float64
	IPReputations        []IPReputation
	DomainReputation     string // HIGH, MEDIUM, LOW, BAD
	SPFSuccessRate       float64
	DKIMSuccessRate      float64
	DMARCSuccessRate     float64
}

// IPReputation holds per-IP reputation from Google Postmaster.
type IPReputation struct {
	IP         string
	Reputation string
	SampleIPs  []string
}

// GetDomainReputation retrieves reputation data for a domain.
func (c *Client) GetDomainReputation(ctx context.Context, domain string) (*DomainReputation, error) {
	domainName := fmt.Sprintf("domains/%s", domain)

	resp, err := c.svc.Domains.TrafficStats.List(domainName).Context(ctx).Do()
	if err != nil {
		return nil, fmt.Errorf("fetching traffic stats for %s: %w", domain, err)
	}

	rep := &DomainReputation{Domain: domain}

	if len(resp.TrafficStats) > 0 {
		latest := resp.TrafficStats[0]
		rep.UserReportedSpamRate = latest.UserReportedSpamRatio
		rep.DomainReputation = latest.DomainReputation
		rep.SPFSuccessRate = latest.SpfSuccessRatio
		rep.DKIMSuccessRate = latest.DkimSuccessRatio
		rep.DMARCSuccessRate = latest.DmarcSuccessRatio
	}

	return rep, nil
}
