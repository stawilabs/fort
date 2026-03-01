package logtail

import (
	"bufio"
	"context"
	"io"
	"os"
	"regexp"
	"strings"
	"time"

	"github.com/pitabwire/util"
	"google.golang.org/protobuf/types/known/timestamppb"

	deliverabilityv1 "github.com/antinvestor/stawi-email/gen/go/deliverability/v1"

	"github.com/antinvestor/stawi-email/apps/agent/service/upstream"
)

// Tailer watches a Postfix mail log and reports delivery events to the control plane.
type Tailer struct {
	client   *upstream.Client
	logPath  string
	nodeID   string
	batchMax int
	interval time.Duration
}

// NewTailer creates a new mail log tailer.
func NewTailer(client *upstream.Client, logPath, nodeID string) *Tailer {
	return &Tailer{
		client:   client,
		logPath:  logPath,
		nodeID:   nodeID,
		batchMax: 100,
		interval: 5 * time.Second,
	}
}

// statusPattern matches Postfix delivery status lines.
// Example: "Jan  1 00:00:00 host postfix/smtp[1234]: QUEUEID: to=<addr>, relay=..., status=sent (250 OK)"
var statusPattern = regexp.MustCompile(
	`postfix/smtp\[\d+\]:\s+([A-Z0-9]+):\s+to=<([^>]*)>.*relay=([^,]*).*status=(\w+)\s+\((.+)\)`,
)

// Run starts tailing the mail log. Blocks until ctx is cancelled.
func (t *Tailer) Run(ctx context.Context) error {
	log := util.Log(ctx)
	log.Info("starting mail log tailer", "path", t.logPath, "node_id", t.nodeID)

	f, err := os.Open(t.logPath)
	if err != nil {
		return err
	}
	defer f.Close()

	// Seek to end of file (only process new lines)
	if _, err := f.Seek(0, io.SeekEnd); err != nil {
		return err
	}

	scanner := bufio.NewScanner(f)
	batch := make([]*deliverabilityv1.DeliveryEvent, 0, t.batchMax)
	ticker := time.NewTicker(t.interval)
	defer ticker.Stop()

	for {
		select {
		case <-ctx.Done():
			// Flush remaining batch
			if len(batch) > 0 {
				t.flush(ctx, batch)
			}
			return ctx.Err()

		case <-ticker.C:
			// Read available lines
			for scanner.Scan() {
				line := scanner.Text()
				if evt := t.parseLine(line); evt != nil {
					batch = append(batch, evt)
					if len(batch) >= t.batchMax {
						t.flush(ctx, batch)
						batch = batch[:0]
					}
				}
			}

			// Flush whatever we have
			if len(batch) > 0 {
				t.flush(ctx, batch)
				batch = batch[:0]
			}
		}
	}
}

func (t *Tailer) parseLine(line string) *deliverabilityv1.DeliveryEvent {
	matches := statusPattern.FindStringSubmatch(line)
	if matches == nil {
		return nil
	}

	queueID := matches[1]
	recipient := matches[2]
	status := matches[4]
	responseText := matches[5]

	recipientDomain := ""
	if idx := strings.LastIndex(recipient, "@"); idx >= 0 {
		recipientDomain = recipient[idx+1:]
	}

	return &deliverabilityv1.DeliveryEvent{
		MtaNodeId:       t.nodeID,
		QueueId:         queueID,
		RecipientDomain: recipientDomain,
		Status:          mapPostfixStatus(status),
		ResponseText:    responseText,
		Timestamp:       timestamppb.Now(),
	}
}

func (t *Tailer) flush(ctx context.Context, events []*deliverabilityv1.DeliveryEvent) {
	log := util.Log(ctx)

	accepted, err := t.client.ReportDelivery(ctx, events)
	if err != nil {
		log.WithError(err).Warn("failed to report delivery events", "count", len(events))
		return
	}

	log.Debug("reported delivery events", "sent", len(events), "accepted", accepted)
}

func mapPostfixStatus(status string) string {
	switch strings.ToLower(status) {
	case "sent":
		return "sent"
	case "deferred":
		return "deferred"
	case "bounced":
		return "bounced"
	case "expired":
		return "expired"
	default:
		return status
	}
}
