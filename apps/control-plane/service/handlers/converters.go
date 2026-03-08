package handlers

import (
	"strings"

	deliverabilityv1 "github.com/antinvestor/stawi-email/gen/go/deliverability/v1"

	"google.golang.org/protobuf/types/known/timestamppb"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/models"
)

// --- SendingDomain converters ---

func domainToProto(sd *models.SendingDomain) *deliverabilityv1.SendingDomain {
	if sd == nil {
		return nil
	}

	return &deliverabilityv1.SendingDomain{
		Id:             sd.GetID(),
		TenantId:       sd.TenantID,
		Domain:         sd.Domain,
		State:          domainStateToProto(sd.State),
		SpfRecord:      sd.SPFRecord,
		SpfLookupCount: toInt32(sd.SPFLookupCount),
		SpfVerified:    sd.SPFVerifiedAt != nil,
		DmarcPolicy:    sd.DMARCPolicy,
		DmarcPct:       toInt32(sd.DMARCPct),
		DmarcRua:       sd.DMARCRUA,
		DmarcVerified:  sd.DMARCVerifiedAt != nil,
		CreatedAt:      timestamppb.New(sd.CreatedAt),
		ModifiedAt:     timestamppb.New(sd.ModifiedAt),
	}
}

func domainStateToProto(state string) deliverabilityv1.DomainState {
	switch strings.ToUpper(state) {
	case "CREATED":
		return deliverabilityv1.DomainState_DOMAIN_STATE_CREATED
	case "PENDING_VERIFICATION":
		return deliverabilityv1.DomainState_DOMAIN_STATE_PENDING_VERIFICATION
	case stateActive:
		return deliverabilityv1.DomainState_DOMAIN_STATE_ACTIVE
	case "SUSPENDED":
		return deliverabilityv1.DomainState_DOMAIN_STATE_SUSPENDED
	case "VERIFICATION_FAILED":
		return deliverabilityv1.DomainState_DOMAIN_STATE_VERIFICATION_FAILED
	case "DNS_ERROR":
		return deliverabilityv1.DomainState_DOMAIN_STATE_VERIFICATION_FAILED
	default:
		return deliverabilityv1.DomainState_DOMAIN_STATE_UNSPECIFIED
	}
}

// --- DKIMKey converters ---

func dkimKeyToProto(dk *models.DKIMKey) *deliverabilityv1.DKIMKey {
	if dk == nil {
		return nil
	}

	pb := &deliverabilityv1.DKIMKey{
		Id:        dk.GetID(),
		DomainId:  dk.DomainID,
		Selector:  dk.Selector,
		Algorithm: dk.Algorithm,
		PublicKey: dk.PublicKey,
		State:     dkimStateToProto(dk.State),
		CreatedAt: timestamppb.New(dk.CreatedAt),
	}
	if dk.ActivatedAt != nil {
		pb.ActivatedAt = timestamppb.New(*dk.ActivatedAt)
	}
	if dk.RetiredAt != nil {
		pb.RetiredAt = timestamppb.New(*dk.RetiredAt)
	}
	return pb
}

func dkimStateToProto(state string) deliverabilityv1.DKIMKeyState {
	switch strings.ToUpper(state) {
	case "GENERATED":
		return deliverabilityv1.DKIMKeyState_DKIM_KEY_STATE_GENERATED
	case "PROPAGATING":
		return deliverabilityv1.DKIMKeyState_DKIM_KEY_STATE_PROPAGATING
	case stateActive:
		return deliverabilityv1.DKIMKeyState_DKIM_KEY_STATE_ACTIVE
	case "RETIRING":
		return deliverabilityv1.DKIMKeyState_DKIM_KEY_STATE_RETIRING
	case "RETIRED":
		return deliverabilityv1.DKIMKeyState_DKIM_KEY_STATE_RETIRED
	case "REVOKED":
		return deliverabilityv1.DKIMKeyState_DKIM_KEY_STATE_REVOKED
	default:
		return deliverabilityv1.DKIMKeyState_DKIM_KEY_STATE_UNSPECIFIED
	}
}

// --- IPPool converters ---

func ipPoolToProto(pool *models.IPPool) *deliverabilityv1.IPPool {
	if pool == nil {
		return nil
	}

	return &deliverabilityv1.IPPool{
		Id:        pool.GetID(),
		TenantId:  pool.TenantID,
		Name:      pool.Name,
		Purpose:   pool.Purpose,
		State:     pool.State,
		CreatedAt: timestamppb.New(pool.CreatedAt),
	}
}

// --- IPAddress converters ---

func ipAddressToProto(ip *models.IPAddress) *deliverabilityv1.IPAddress {
	if ip == nil {
		return nil
	}

	return &deliverabilityv1.IPAddress{
		Id:          ip.GetID(),
		PoolId:      ip.PoolID,
		Ip:          ip.IP,
		PtrRecord:   ip.PTRRecord,
		WarmupState: warmupStateToProto(ip.WarmupState),
		WarmupDay:   toInt32(ip.WarmupDay),
		CreatedAt:   timestamppb.New(ip.CreatedAt),
	}
}

func warmupStateToProto(state string) deliverabilityv1.WarmupState {
	switch strings.ToUpper(state) {
	case "NEW":
		return deliverabilityv1.WarmupState_WARMUP_STATE_NEW
	case "WARMING":
		return deliverabilityv1.WarmupState_WARMUP_STATE_WARMING
	case "PAUSED":
		return deliverabilityv1.WarmupState_WARMUP_STATE_PAUSED
	case "WARM":
		return deliverabilityv1.WarmupState_WARMUP_STATE_WARM
	case "COOLING":
		return deliverabilityv1.WarmupState_WARMUP_STATE_COOLING
	default:
		return deliverabilityv1.WarmupState_WARMUP_STATE_UNSPECIFIED
	}
}

// --- WarmupPlan converters ---

func warmupPlanToProto(plan *models.WarmupPlan) *deliverabilityv1.WarmupPlan {
	if plan == nil {
		return nil
	}

	return &deliverabilityv1.WarmupPlan{
		Id:         plan.GetID(),
		PoolId:     plan.PoolID,
		DomainId:   plan.DomainID,
		State:      warmupStateToProto(plan.State),
		CurrentDay: toInt32(plan.CurrentDay),
		CreatedAt:  timestamppb.New(plan.CreatedAt),
	}
}

// --- Policy converters ---

func policyToProto(pol *models.Policy) *deliverabilityv1.Policy {
	if pol == nil {
		return nil
	}

	return &deliverabilityv1.Policy{
		Id:              pol.GetID(),
		TenantId:        pol.TenantID,
		Name:            pol.Name,
		Priority:        toInt32(pol.Priority),
		CooldownSeconds: toInt32(pol.CooldownSeconds),
		CreatedAt:       timestamppb.New(pol.CreatedAt),
	}
}

// --- MTANode converters ---

func mtaNodeToProto(node *models.MTANode) *deliverabilityv1.MTANode {
	if node == nil {
		return nil
	}

	pb := &deliverabilityv1.MTANode{
		Id:       node.GetID(),
		TenantId: node.TenantID,
		NodeType: node.NodeType,
		Hostname: node.Hostname,
		State:    node.State,
	}
	if node.LastSeen != nil {
		pb.LastSeen = timestamppb.New(*node.LastSeen)
	}
	return pb
}

// --- ReputationSnapshot converters ---

func reputationToProto(snapshot *models.ReputationSnapshot) *deliverabilityv1.ReputationSnapshot {
	if snapshot == nil {
		return nil
	}

	return &deliverabilityv1.ReputationSnapshot{
		Domain:         snapshot.Domain,
		Ip:             snapshot.IP,
		Isp:            snapshot.ISP,
		Score:          float32(snapshot.Score),
		Band:           reputationBandToProto(snapshot.Band),
		BounceRate:     float32(snapshot.BounceRate),
		DeferralRate:   float32(snapshot.DeferralRate),
		ComplaintRate:  float32(snapshot.ComplaintRate),
		DkimPassRate:   float32(snapshot.DKIMPassRate),
		SpfPassRate:    float32(snapshot.SPFPassRate),
		BlocklistCount: toInt32(snapshot.BlocklistHits),
		ComputedAt:     timestamppb.New(snapshot.ComputedAt),
	}
}

func reputationBandToProto(band string) deliverabilityv1.ReputationBand {
	switch strings.ToLower(band) {
	case "excellent":
		return deliverabilityv1.ReputationBand_REPUTATION_BAND_EXCELLENT
	case "good":
		return deliverabilityv1.ReputationBand_REPUTATION_BAND_GOOD
	case "fair":
		return deliverabilityv1.ReputationBand_REPUTATION_BAND_FAIR
	case "poor", "bad":
		return deliverabilityv1.ReputationBand_REPUTATION_BAND_BAD
	case "critical":
		return deliverabilityv1.ReputationBand_REPUTATION_BAND_CRITICAL
	default:
		return deliverabilityv1.ReputationBand_REPUTATION_BAND_UNSPECIFIED
	}
}
