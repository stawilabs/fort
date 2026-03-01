package reputation

// Weights for reputation score components.
const (
	WeightBounceRate    = 0.25
	WeightDeferralRate  = 0.10
	WeightComplaintRate = 0.25
	WeightDKIMPassRate  = 0.15
	WeightSPFPassRate   = 0.10
	WeightBlocklistHits = 0.10
	WeightExternalScore = 0.05
)

// Signals holds the input signals for reputation scoring.
type Signals struct {
	BounceRate    float64 // 0-1, lower is better
	DeferralRate  float64 // 0-1, lower is better
	ComplaintRate float64 // 0-1, lower is better
	DKIMPassRate  float64 // 0-1, higher is better
	SPFPassRate   float64 // 0-1, higher is better
	BlocklistHits int     // 0+, lower is better
	ExternalScore float64 // 0-100, normalized external score
}

// ComputeScore calculates a reputation score from 0-100.
// Higher is better.
func ComputeScore(s Signals) float64 {
	// Invert rates where lower is better (convert to "goodness" scores)
	bounceGoodness := (1 - s.BounceRate) * 100
	deferralGoodness := (1 - s.DeferralRate) * 100
	complaintGoodness := (1 - s.ComplaintRate) * 100
	dkimGoodness := s.DKIMPassRate * 100
	spfGoodness := s.SPFPassRate * 100

	// Blocklist hits: 0 = 100, 1 = 50, 2 = 25, 3+ = 0
	var blocklistGoodness float64
	switch {
	case s.BlocklistHits == 0:
		blocklistGoodness = 100
	case s.BlocklistHits == 1:
		blocklistGoodness = 50
	case s.BlocklistHits == 2:
		blocklistGoodness = 25
	default:
		blocklistGoodness = 0
	}

	score := bounceGoodness*WeightBounceRate +
		deferralGoodness*WeightDeferralRate +
		complaintGoodness*WeightComplaintRate +
		dkimGoodness*WeightDKIMPassRate +
		spfGoodness*WeightSPFPassRate +
		blocklistGoodness*WeightBlocklistHits +
		s.ExternalScore*WeightExternalScore

	// Clamp to 0-100
	if score < 0 {
		score = 0
	}
	if score > 100 {
		score = 100
	}
	return score
}

// ScoreToBand maps a numeric score to a band label.
func ScoreToBand(score float64) string {
	switch {
	case score >= 90:
		return "excellent"
	case score >= 75:
		return "good"
	case score >= 50:
		return "fair"
	case score >= 25:
		return "poor"
	default:
		return "critical"
	}
}
