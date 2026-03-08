package reputation

const (
	reputationScoreMax          = 100.0
	blocklistHitPenaltySingle   = 50.0
	blocklistHitPenaltyDouble   = 25.0
	blocklistHitCountDouble     = 2
	scoreBandExcellentThreshold = 90.0
	scoreBandGoodThreshold      = 75.0
	scoreBandFairThreshold      = 50.0
	scoreBandPoorThreshold      = 25.0
)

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
	bounceGoodness := (1 - s.BounceRate) * reputationScoreMax
	deferralGoodness := (1 - s.DeferralRate) * reputationScoreMax
	complaintGoodness := (1 - s.ComplaintRate) * reputationScoreMax
	dkimGoodness := s.DKIMPassRate * reputationScoreMax
	spfGoodness := s.SPFPassRate * reputationScoreMax

	// Blocklist hits: 0 = 100, 1 = 50, 2 = 25, 3+ = 0
	var blocklistGoodness float64
	switch s.BlocklistHits {
	case 0:
		blocklistGoodness = reputationScoreMax
	case 1:
		blocklistGoodness = blocklistHitPenaltySingle
	case blocklistHitCountDouble:
		blocklistGoodness = blocklistHitPenaltyDouble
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
	if score > reputationScoreMax {
		score = reputationScoreMax
	}
	return score
}

// ScoreToBand maps a numeric score to a band label.
func ScoreToBand(score float64) string {
	switch {
	case score >= scoreBandExcellentThreshold:
		return "excellent"
	case score >= scoreBandGoodThreshold:
		return "good"
	case score >= scoreBandFairThreshold:
		return "fair"
	case score >= scoreBandPoorThreshold:
		return "poor"
	default:
		return "critical"
	}
}
