package postfix

import (
	"bufio"
	"context"
	"fmt"
	"net"
	"strings"
	"sync"
	"time"

	"github.com/pitabwire/util"

	"github.com/antinvestor/stawi-email/apps/agent/service/upstream"
)

// TransportMap implements the Postfix TCP table protocol for transport lookups.
// Protocol: "get key\n" → "200 value\n" or "500 error\n".
type TransportMap struct {
	client      *upstream.Client
	addr        string
	idleTimeout time.Duration
	sema        chan struct{}

	mu    sync.RWMutex
	cache map[string]cachedRoute
}

type cachedRoute struct {
	transport string
	expiresAt time.Time
}

const routeCacheTTL = 5 * time.Minute

// NewTransportMap creates a new Postfix TCP transport map server.
func NewTransportMap(client *upstream.Client, port int, maxConcurrent int, idleTimeout time.Duration) *TransportMap {
	if maxConcurrent <= 0 {
		maxConcurrent = 512
	}
	return &TransportMap{
		client:      client,
		addr:        fmt.Sprintf(":%d", port),
		idleTimeout: idleTimeout,
		sema:        make(chan struct{}, maxConcurrent),
		cache:       make(map[string]cachedRoute),
	}
}

// Serve starts listening for Postfix TCP table lookups.
func (t *TransportMap) Serve(ctx context.Context) error {
	return serveConnections(
		ctx,
		t.addr,
		"postfix transport map server listening",
		"rejecting connection: transport map at capacity",
		t.sema,
		t.handleConnection,
	)
}

func (t *TransportMap) handleConnection(ctx context.Context, conn net.Conn) {
	defer func() {
		if closeErr := conn.Close(); closeErr != nil {
			return
		}
	}()
	defer func() { <-t.sema }()
	if t.idleTimeout > 0 {
		_ = conn.SetDeadline(time.Now().Add(t.idleTimeout))
	}

	scanner := bufio.NewScanner(conn)
	for scanner.Scan() {
		line := scanner.Text()
		command, key, ok := strings.Cut(line, " ")
		if !ok || command != "get" {
			writeLine(conn, "500 bad request\n")
			continue
		}

		transport := t.lookupTransport(ctx, strings.TrimSpace(key))
		writeLine(conn, fmt.Sprintf("200 %s\n", sanitizeResponseValue(transport)))
		if t.idleTimeout > 0 {
			_ = conn.SetDeadline(time.Now().Add(t.idleTimeout))
		}
	}

	if scanErr := scanner.Err(); scanErr != nil {
		util.Log(ctx).WithError(scanErr).Debug("transport map connection read error")
	}
}

func (t *TransportMap) lookupTransport(ctx context.Context, domain string) string {
	// Check cache
	t.mu.RLock()
	if cached, ok := t.cache[domain]; ok && time.Now().Before(cached.expiresAt) {
		t.mu.RUnlock()
		return cached.transport
	}
	t.mu.RUnlock()

	// Query control plane
	transport, _, err := t.client.GetRouting(ctx, domain, domain)
	if err != nil {
		util.Log(ctx).WithError(err).Debug("routing lookup failed, using default", "domain", domain)
		transport = "smtp"
	}

	// Cache result
	t.mu.Lock()
	t.cache[domain] = cachedRoute{
		transport: transport,
		expiresAt: time.Now().Add(routeCacheTTL),
	}
	t.mu.Unlock()

	return transport
}
