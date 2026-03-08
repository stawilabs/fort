package postfix

import (
	"bufio"
	"context"
	"fmt"
	"net"
	"strings"
	"time"

	"github.com/pitabwire/util"

	"github.com/antinvestor/stawi-email/apps/agent/service/upstream"
)

const postfixActionDunno = "DUNNO"

// PolicyServer implements the Postfix policy delegation protocol over TCP.
// CRITICAL: Default action on ANY error is DUNNO (graceful degradation — mail must not stop).
type PolicyServer struct {
	client      *upstream.Client
	addr        string
	idleTimeout time.Duration
	sema        chan struct{}
}

// NewPolicyServer creates a new Postfix policy server.
func NewPolicyServer(client *upstream.Client, port int, maxConcurrent int, idleTimeout time.Duration) *PolicyServer {
	if maxConcurrent <= 0 {
		maxConcurrent = 512
	}
	return &PolicyServer{
		client:      client,
		addr:        fmt.Sprintf(":%d", port),
		idleTimeout: idleTimeout,
		sema:        make(chan struct{}, maxConcurrent),
	}
}

// Serve starts listening for Postfix policy delegation connections.
// Blocks until ctx is cancelled.
func (s *PolicyServer) Serve(ctx context.Context) error {
	return serveConnections(
		ctx,
		s.addr,
		"postfix policy server listening",
		"rejecting connection: policy server at capacity",
		s.sema,
		s.handleConnection,
	)
}

// handleConnection processes a single Postfix policy delegation session.
// Protocol: key=value pairs separated by newlines, terminated by empty line.
// Response: action=VALUE\n\n.
func (s *PolicyServer) handleConnection(ctx context.Context, conn net.Conn) {
	defer func() {
		if closeErr := conn.Close(); closeErr != nil {
			return
		}
	}()
	defer func() { <-s.sema }()
	if s.idleTimeout > 0 {
		_ = conn.SetDeadline(time.Now().Add(s.idleTimeout))
	}

	scanner := bufio.NewScanner(conn)
	attrs := make(map[string]string)

	for scanner.Scan() {
		line := scanner.Text()
		if line == "" {
			// End of request — process and respond
			action := s.processRequest(ctx, attrs)
			writeLine(conn, fmt.Sprintf("action=%s\n\n", sanitizeResponseValue(action)))
			if s.idleTimeout > 0 {
				_ = conn.SetDeadline(time.Now().Add(s.idleTimeout))
			}

			// Reset for next request in same connection
			attrs = make(map[string]string)
			continue
		}

		key, value, ok := strings.Cut(line, "=")
		if ok {
			attrs[key] = value
		}
	}

	if scanErr := scanner.Err(); scanErr != nil {
		util.Log(ctx).WithError(scanErr).Debug("policy connection read error")
	}
}

// processRequest delegates policy check to control plane.
// Returns Postfix action string: DUNNO, REJECT, DEFER_IF_PERMIT, etc.
func (s *PolicyServer) processRequest(ctx context.Context, attrs map[string]string) string {
	log := util.Log(ctx)

	sender := attrs["sender"]
	recipient := attrs["recipient"]
	clientAddr := attrs["client_address"]
	saslUser := attrs["sasl_username"]
	queueID := attrs["queue_id"]

	action, reason, err := s.client.PolicyCheck(ctx, sender, recipient, clientAddr, saslUser, queueID)
	if err != nil {
		log.WithError(err).Warn("policy check failed, returning DUNNO",
			"sender", sender, "recipient", recipient)
		return postfixActionDunno
	}

	// Map control plane actions to Postfix actions
	switch strings.ToUpper(action) {
	case "REJECT":
		return fmt.Sprintf("REJECT %s", reason)
	case "DEFER":
		return fmt.Sprintf("DEFER_IF_PERMIT %s", reason)
	case postfixActionDunno:
		return postfixActionDunno
	default:
		return postfixActionDunno
	}
}
