package logtail

import (
	"context"
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"sort"
	"time"

	"github.com/pitabwire/util"

	deliverabilityv1 "github.com/antinvestor/stawi-email/gen/go/deliverability/v1"
)

const (
	maxSpooledBatchReplays = 10
	spoolFileMode          = 0o600
)

type spool struct {
	dir string
}

func newSpool(dir string) (*spool, error) {
	if dir == "" {
		return &spool{}, nil
	}
	if err := os.MkdirAll(dir, 0o750); err != nil {
		return nil, err
	}
	return &spool{dir: dir}, nil
}

func (s *spool) enqueue(events []*deliverabilityv1.DeliveryEvent) error {
	if s == nil || s.dir == "" || len(events) == 0 {
		return nil
	}

	payload, err := json.Marshal(&deliverabilityv1.ReportDeliveryRequest{Events: events})
	if err != nil {
		return err
	}

	name := filepath.Join(s.dir, fmt.Sprintf("%d-%d.json", time.Now().UTC().UnixNano(), os.Getpid()))
	tmpName := name + ".tmp"
	if writeErr := os.WriteFile(tmpName, payload, spoolFileMode); writeErr != nil {
		return writeErr
	}
	return os.Rename(tmpName, name)
}

func (s *spool) retry(
	ctx context.Context,
	report func(context.Context, []*deliverabilityv1.DeliveryEvent) (int32, error),
) {
	if s == nil || s.dir == "" {
		return
	}

	entries, err := os.ReadDir(s.dir)
	if err != nil {
		util.Log(ctx).WithError(err).Warn("failed to read mail event spool")
		return
	}
	sort.Slice(entries, func(i, j int) bool { return entries[i].Name() < entries[j].Name() })

	for idx, entry := range entries {
		if idx >= maxSpooledBatchReplays {
			return
		}
		if entry.IsDir() {
			continue
		}

		path := filepath.Join(s.dir, entry.Name())
		payload, readErr := os.ReadFile(path)
		if readErr != nil {
			util.Log(ctx).WithError(readErr).Warn("failed to read spooled delivery batch", "path", path)
			continue
		}

		req := &deliverabilityv1.ReportDeliveryRequest{}
		if unmarshalErr := json.Unmarshal(payload, req); unmarshalErr != nil {
			util.Log(ctx).WithError(unmarshalErr).Warn("failed to decode spooled delivery batch", "path", path)
			continue
		}

		if _, reportErr := report(ctx, req.GetEvents()); reportErr != nil {
			util.Log(ctx).WithError(reportErr).Warn("failed to replay spooled delivery batch", "path", path)
			return
		}

		if removeErr := os.Remove(path); removeErr != nil {
			util.Log(ctx).WithError(removeErr).Warn("failed to remove replayed delivery batch", "path", path)
		}
	}
}
