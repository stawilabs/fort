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
// Protocol: "get key\n" → "200 value\n" or "500 error\n"
type TransportMap struct {
	client *upstream.Client
	addr   string

	mu    sync.RWMutex
	cache map[string]cachedRoute
}

type cachedRoute struct {
	transport string
	expiresAt time.Time
}

const routeCacheTTL = 5 * time.Minute

// NewTransportMap creates a new Postfix TCP transport map server.
func NewTransportMap(client *upstream.Client, port int) *TransportMap {
	return &TransportMap{
		client: client,
		addr:   fmt.Sprintf(":%d", port),
		cache:  make(map[string]cachedRoute),
	}
}

// Serve starts listening for Postfix TCP table lookups.
func (t *TransportMap) Serve(ctx context.Context) error {
	log := util.Log(ctx)

	ln, err := net.Listen("tcp", t.addr)
	if err != nil {
		return fmt.Errorf("listen %s: %w", t.addr, err)
	}
	defer ln.Close()

	log.Info("postfix transport map server listening", "addr", t.addr)

	go func() {
		<-ctx.Done()
		ln.Close()
	}()

	for {
		conn, acceptErr := ln.Accept()
		if acceptErr != nil {
			select {
			case <-ctx.Done():
				return ctx.Err()
			default:
				log.WithError(acceptErr).Error("accept failed")
				continue
			}
		}
		go t.handleConnection(ctx, conn)
	}
}

func (t *TransportMap) handleConnection(ctx context.Context, conn net.Conn) {
	log := util.Log(ctx)
	defer conn.Close()

	scanner := bufio.NewScanner(conn)
	for scanner.Scan() {
		line := scanner.Text()
		parts := strings.SplitN(line, " ", 2)
		if len(parts) != 2 || parts[0] != "get" {
			fmt.Fprintf(conn, "500 bad request\n")
			continue
		}

		key := strings.TrimSpace(parts[1])
		transport := t.lookupTransport(ctx, key)
		fmt.Fprintf(conn, "200 %s\n", transport)
	}

	if err := scanner.Err(); err != nil {
		log.WithError(err).Debug("transport map connection read error")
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
