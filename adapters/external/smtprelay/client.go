package smtprelay

import (
	"context"
	"errors"
	"net"
	"net/smtp"
	"strings"
)

type Client struct {
	addr     string
	host     string
	username string
	password string
}

func New(addr, username, password string) *Client {
	host := addr
	if h, _, err := net.SplitHostPort(addr); err == nil {
		host = h
	}
	return &Client{
		addr:     addr,
		host:     host,
		username: username,
		password: password,
	}
}

func (c *Client) Send(_ context.Context, from string, recipients []string, raw []byte) error {
	if c == nil || strings.TrimSpace(c.addr) == "" {
		return errors.New("smtp relay not configured")
	}

	var auth smtp.Auth
	if c.username != "" {
		auth = smtp.PlainAuth("", c.username, c.password, c.host)
	}

	return smtp.SendMail(c.addr, auth, from, recipients, raw)
}
