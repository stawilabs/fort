package events

import (
	"context"
	"encoding/json"
	"fmt"

	"github.com/pitabwire/util"
	"go.opentelemetry.io/otel/attribute"

	"github.com/stawilabs/fort/apps/control-plane/service/business/metrics"
	"github.com/stawilabs/fort/apps/control-plane/service/models"
	"github.com/stawilabs/fort/apps/control-plane/service/repository"
)

// DeliveryIngester is a SubscribeWorker that processes delivery events from the signals.delivery queue.
type DeliveryIngester struct {
	deliveryEventRepo repository.DeliveryEventRepository
	domainRepo        repository.DomainRepository
}

func NewDeliveryIngester(
	deliveryEventRepo repository.DeliveryEventRepository,
	domainRepo repository.DomainRepository,
) *DeliveryIngester {
	return &DeliveryIngester{deliveryEventRepo: deliveryEventRepo, domainRepo: domainRepo}
}

func (w *DeliveryIngester) Handle(ctx context.Context, _ map[string]string, message []byte) error {
	log := util.Log(ctx)

	var event models.DeliveryEvent
	if err := json.Unmarshal(message, &event); err != nil {
		log.WithError(err).Error("failed to unmarshal delivery event")
		return fmt.Errorf("unmarshal delivery event: %w", err)
	}

	// The event belongs to the sending domain's tenant and partition, not to
	// whoever published it.
	writeCtx := repository.OwnedByDomain(ctx, w.domainRepo, event.SenderDomain, &event.BaseModel)

	if err := w.deliveryEventRepo.CreateOrIgnore(writeCtx, &event); err != nil {
		return fmt.Errorf("insert delivery event: %w", err)
	}

	eventType := event.Status
	if eventType == "" {
		eventType = "unknown"
	}
	metrics.DeliveryEvents.Add(ctx, 1, attribute.String("event_type", eventType))

	log.Debug("delivery event ingested",
		"queue_id", event.QueueID,
		"status", event.Status,
		"sender_domain", event.SenderDomain,
	)

	return nil
}
