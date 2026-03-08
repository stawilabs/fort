package logtail

import (
	"bufio"
	"context"
	"errors"
	"io"
	"os"
	"path/filepath"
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
	spool    *spool
}

const (
	defaultBatchMax      = 100
	defaultFlushInterval = 5 * time.Second
)

// NewTailer creates a new mail log tailer.
func NewTailer(client *upstream.Client, logPath, nodeID, spoolDir string) (*Tailer, error) {
	s, err := newSpool(spoolDir)
	if err != nil {
		return nil, err
	}
	return &Tailer{
		client:   client,
		logPath:  filepath.Clean(logPath),
		nodeID:   nodeID,
		batchMax: defaultBatchMax,
		interval: defaultFlushInterval,
		spool:    s,
	}, nil
}

// statusPattern matches Postfix delivery status lines.
// Example: "Jan  1 00:00:00 host postfix/smtp[1234]: QUEUEID: to=<addr>, relay=..., status=sent (250 OK)".
var statusPattern = regexp.MustCompile(
	`postfix/smtp\[\d+\]:\s+([A-Z0-9]+):\s+to=<([^>]*)>.*relay=([^,]*).*status=(\w+)\s+\((.+)\)`,
)

// Run starts tailing the mail log. Blocks until ctx is cancelled.
//
//nolint:gocognit // Log tailing is stateful and clearer as a single loop.
func (t *Tailer) Run(ctx context.Context) error {
	log := util.Log(ctx)
	log.Info("starting mail log tailer", "path", t.logPath, "node_id", t.nodeID)

	var current *os.File
	var currentOffset int64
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
			if current != nil {
				closeLogFile(ctx, current, "close current mail log")
			}
			return ctx.Err()

		case <-ticker.C:
			if t.spool != nil {
				t.spool.retry(ctx, t.client.ReportDelivery)
			}

			var err error
			current, currentOffset, err = t.ensureOpenFile(current, currentOffset)
			if err != nil {
				log.WithError(err).Warn("failed to open mail log")
				continue
			}

			// Read available lines
			scanner := bufio.NewScanner(current)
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
			if scanErr := scanner.Err(); scanErr != nil && !errors.Is(scanErr, io.EOF) {
				log.WithError(scanErr).Warn("mail log scan failed")
			}
			currentOffset, _ = current.Seek(0, io.SeekCurrent)

			// Flush whatever we have
			if len(batch) > 0 {
				t.flush(ctx, batch)
				batch = batch[:0]
			}
		}
	}
}

func closeLogFile(ctx context.Context, file *os.File, action string) {
	if closeErr := file.Close(); closeErr != nil {
		util.Log(ctx).WithError(closeErr).Warn(action)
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
		if t.spool != nil {
			if spoolErr := t.spool.enqueue(events); spoolErr != nil {
				log.WithError(spoolErr).Error("failed to spool delivery events", "count", len(events))
			}
		}
		log.WithError(err).Warn("failed to report delivery events", "count", len(events))
		return
	}

	log.Debug("reported delivery events", "sent", len(events), "accepted", accepted)
}

func (t *Tailer) ensureOpenFile(current *os.File, currentOffset int64) (*os.File, int64, error) {
	//nolint:gosec // The log path is operator-configured, cleaned in NewTailer, and not user-supplied request data.
	pathInfo, err := os.Stat(t.logPath)
	if err != nil {
		return current, currentOffset, err
	}

	if current == nil {
		//nolint:gosec // The log path is operator-configured, cleaned in NewTailer, and not user-supplied request data.
		f, openErr := os.Open(t.logPath)
		if openErr != nil {
			return nil, 0, openErr
		}
		offset, seekErr := f.Seek(0, io.SeekEnd)
		if seekErr != nil {
			_ = f.Close()
			return nil, 0, seekErr
		}
		return f, offset, nil
	}

	currentInfo, err := current.Stat()
	if err != nil {
		closeLogFile(context.Background(), current, "close stale mail log")
		return nil, 0, err
	}

	if !os.SameFile(currentInfo, pathInfo) || pathInfo.Size() < currentOffset {
		closeLogFile(context.Background(), current, "rotate mail log")
		//nolint:gosec // The log path is operator-configured, cleaned in NewTailer, and not user-supplied request data.
		f, openErr := os.Open(t.logPath)
		if openErr != nil {
			return nil, 0, openErr
		}
		return f, 0, nil
	}

	return current, currentOffset, nil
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
