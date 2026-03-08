package events

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"

	"github.com/pitabwire/util"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/reputation"
)

// ReputationSignal is a SubscribeWorker that triggers reputation recomputation
// from the signals.reputation queue.
type ReputationSignal struct {
	aggregator *reputation.Aggregator
}

func NewReputationSignal(aggregator *reputation.Aggregator) *ReputationSignal {
	return &ReputationSignal{aggregator: aggregator}
}

type reputationSignalMessage struct {
	Domain string `json:"domain"`
}

func (w *ReputationSignal) Handle(ctx context.Context, _ map[string]string, message []byte) error {
	log := util.Log(ctx)

	var msg reputationSignalMessage
	if err := json.Unmarshal(message, &msg); err != nil {
		log.WithError(err).Error("failed to unmarshal reputation signal")
		return fmt.Errorf("unmarshal reputation signal: %w", err)
	}

	if msg.Domain == "" {
		return errors.New("domain is required in reputation signal")
	}

	snapshot, err := w.aggregator.ComputeAndStore(ctx, msg.Domain)
	if err != nil {
		return fmt.Errorf("compute reputation: %w", err)
	}

	log.Info("reputation recomputed",
		"domain", msg.Domain,
		"score", snapshot.Score,
		"band", snapshot.Band,
	)

	return nil
}
