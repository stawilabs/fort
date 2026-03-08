package events

import (
	"context"
	"fmt"

	"github.com/pitabwire/util"

	dmarcfeedback "github.com/antinvestor/stawi-email/apps/control-plane/service/business/feedback"
)

// DMARCIngester is a SubscribeWorker that processes DMARC aggregate reports
// from the signals.dmarc queue.
type DMARCIngester struct {
	dmarcIngester *dmarcfeedback.DMARCIngester
}

func NewDMARCIngester(dmarcIngester *dmarcfeedback.DMARCIngester) *DMARCIngester {
	return &DMARCIngester{dmarcIngester: dmarcIngester}
}

func (w *DMARCIngester) Handle(ctx context.Context, _ map[string]string, message []byte) error {
	log := util.Log(ctx)

	count, err := w.dmarcIngester.ProcessReport(ctx, message)
	if err != nil {
		log.WithError(err).Error("failed to process DMARC report")
		return fmt.Errorf("process DMARC report: %w", err)
	}

	log.Info("DMARC report ingested", "records", count)
	return nil
}
