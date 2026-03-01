package postfix

import (
	"bufio"
	"context"
	"fmt"
	"net"
	"strings"

	"github.com/pitabwire/util"

	"github.com/antinvestor/stawi-email/apps/agent/service/upstream"
)

// PolicyServer implements the Postfix policy delegation protocol over TCP.
// CRITICAL: Default action on ANY error is DUNNO (graceful degradation — mail must not stop).
type PolicyServer struct {
	client *upstream.Client
	addr   string
}

// NewPolicyServer creates a new Postfix policy server.
func NewPolicyServer(client *upstream.Client, port int) *PolicyServer {
	return &PolicyServer{
		client: client,
		addr:   fmt.Sprintf(":%d", port),
	}
}

// Serve starts listening for Postfix policy delegation connections.
// Blocks until ctx is cancelled.
func (s *PolicyServer) Serve(ctx context.Context) error {
	log := util.Log(ctx)

	ln, err := net.Listen("tcp", s.addr)
	if err != nil {
		return fmt.Errorf("listen %s: %w", s.addr, err)
	}
	defer ln.Close()

	log.Info("postfix policy server listening", "addr", s.addr)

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
		go s.handleConnection(ctx, conn)
	}
}

// handleConnection processes a single Postfix policy delegation session.
// Protocol: key=value pairs separated by newlines, terminated by empty line.
// Response: action=VALUE\n\n
func (s *PolicyServer) handleConnection(ctx context.Context, conn net.Conn) {
	log := util.Log(ctx)
	defer conn.Close()

	scanner := bufio.NewScanner(conn)
	attrs := make(map[string]string)

	for scanner.Scan() {
		line := scanner.Text()
		if line == "" {
			// End of request — process and respond
			action := s.processRequest(ctx, attrs)
			fmt.Fprintf(conn, "action=%s\n\n", action)

			// Reset for next request in same connection
			attrs = make(map[string]string)
			continue
		}

		parts := strings.SplitN(line, "=", 2)
		if len(parts) == 2 {
			attrs[parts[0]] = parts[1]
		}
	}

	if err := scanner.Err(); err != nil {
		log.WithError(err).Debug("policy connection read error")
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
		return "DUNNO"
	}

	// Map control plane actions to Postfix actions
	switch strings.ToUpper(action) {
	case "REJECT":
		return fmt.Sprintf("REJECT %s", reason)
	case "DEFER":
		return fmt.Sprintf("DEFER_IF_PERMIT %s", reason)
	case "DUNNO":
		return "DUNNO"
	default:
		return "DUNNO"
	}
}
