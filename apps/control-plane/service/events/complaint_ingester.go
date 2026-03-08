package events

import (
	"context"
	"fmt"

	"github.com/pitabwire/util"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/feedback"
)

// ComplaintIngester is a SubscribeWorker that processes ARF complaint reports
// from the signals.complaint queue.
type ComplaintIngester struct {
	fblIngester *feedback.FBLIngester
}

func NewComplaintIngester(fblIngester *feedback.FBLIngester) *ComplaintIngester {
	return &ComplaintIngester{fblIngester: fblIngester}
}

func (w *ComplaintIngester) Handle(ctx context.Context, _ map[string]string, message []byte) error {
	log := util.Log(ctx)

	if err := w.fblIngester.ProcessARF(ctx, message); err != nil {
		log.WithError(err).Error("failed to process ARF complaint")
		return fmt.Errorf("process ARF: %w", err)
	}

	return nil
}
