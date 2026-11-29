package scheduler

import (
	"context"
	"fmt"
	"time"

	"github.com/pitabwire/frame/v3/datastore/pool"
	"github.com/pitabwire/util"

	"github.com/stawilabs/fort/adapters/external/blocklist"
	"github.com/stawilabs/fort/apps/control-plane/service/business/identity"
	"github.com/stawilabs/fort/apps/control-plane/service/business/warmup"
	"github.com/stawilabs/fort/apps/control-plane/service/models"
	"github.com/stawilabs/fort/apps/control-plane/service/repository"
)

const (
	dkimCheckEvery      = 6 * time.Hour
	partitionEvery      = 24 * time.Hour
	staleNodeCheckEvery = 5 * time.Minute
	warmupAdvanceEvery  = 24 * time.Hour
	staleNodeThreshold  = 10 * time.Minute
)

// Scheduler runs periodic background tasks for the control plane.
type Scheduler struct {
	dkimManager *identity.DKIMManager
	warmupMgr   *warmup.Manager
	domainRepo  repository.DomainRepository
	ipRepo      repository.IPAddressRepository
	nodeRepo    repository.MTANodeRepository
	warmupRepo  repository.WarmupPlanRepository
	dbPool      pool.Pool

	blocklistCheckInterval time.Duration
	dkimCheckInterval      time.Duration
	partitionInterval      time.Duration
	staleNodeInterval      time.Duration
	warmupAdvanceInterval  time.Duration
}

// NewScheduler creates a new scheduler.
// fieldState is the repository filter key for lifecycle state.
const fieldState = "state"

func NewScheduler(
	dkimManager *identity.DKIMManager,
	warmupMgr *warmup.Manager,
	domainRepo repository.DomainRepository,
	ipRepo repository.IPAddressRepository,
	nodeRepo repository.MTANodeRepository,
	warmupRepo repository.WarmupPlanRepository,
	dbPool pool.Pool,
	blocklistCheckIntervalMin int,
) *Scheduler {
	return &Scheduler{
		dkimManager:            dkimManager,
		warmupMgr:              warmupMgr,
		domainRepo:             domainRepo,
		ipRepo:                 ipRepo,
		nodeRepo:               nodeRepo,
		warmupRepo:             warmupRepo,
		dbPool:                 dbPool,
		blocklistCheckInterval: time.Duration(blocklistCheckIntervalMin) * time.Minute,
		dkimCheckInterval:      dkimCheckEvery,
		partitionInterval:      partitionEvery,
		staleNodeInterval:      staleNodeCheckEvery,
		warmupAdvanceInterval:  warmupAdvanceEvery,
	}
}

// Start launches all periodic tasks. Blocks until ctx is cancelled.
func (s *Scheduler) Start(ctx context.Context) {
	log := util.Log(ctx)
	log.Info("scheduler started")

	go s.runPeriodic(ctx, "dkim_rotation_check", s.dkimCheckInterval, s.checkDKIMRotations)
	go s.runPeriodic(ctx, "blocklist_check", s.blocklistCheckInterval, s.checkBlocklists)
	go s.runPeriodic(ctx, "partition_management", s.partitionInterval, s.createPartitions)
	go s.runPeriodic(ctx, "stale_node_detection", s.staleNodeInterval, s.detectStaleNodes)
	go s.runPeriodic(ctx, "warmup_advance", s.warmupAdvanceInterval, s.advanceWarmupPlans)
}

func (s *Scheduler) runPeriodic(
	ctx context.Context,
	name string,
	interval time.Duration,
	fn func(context.Context) error,
) {
	log := util.Log(ctx)
	// Scheduled tasks span every tenant, so they run as the control plane's
	// allow-listed system principal rather than relying on FailOpen.
	taskCtx := repository.SystemScope(ctx, "scheduler: "+name)
	ticker := time.NewTicker(interval)
	defer ticker.Stop()

	for {
		select {
		case <-ctx.Done():
			log.Info("scheduler task stopped", "task", name)
			return
		case <-ticker.C:
			if err := fn(taskCtx); err != nil {
				log.WithError(err).Error("scheduled task failed", "task", name)
			}
		}
	}
}

// checkDKIMRotations checks all active domains for keys needing rotation.
func (s *Scheduler) checkDKIMRotations(ctx context.Context) error {
	log := util.Log(ctx)

	domains, err := s.domainRepo.GetAllBy(ctx, map[string]any{fieldState: models.StateActive}, 0, 0)
	if err != nil {
		return fmt.Errorf("list active domains: %w", err)
	}

	for _, domain := range domains {
		needed, reason, checkErr := s.dkimManager.CheckRotationNeeded(ctx, domain.GetID())
		if checkErr != nil {
			log.WithError(checkErr).Error("check rotation needed failed", "domain", domain.Domain)
			continue
		}
		if needed {
			log.Info("DKIM rotation needed", "domain", domain.Domain, "reason", reason)
			if emitErr := s.dkimManager.EmitRotationNeeded(
				ctx,
				domain.GetID(),
				domain.Domain,
				"",
				reason,
			); emitErr != nil {
				log.WithError(emitErr).Error("failed to emit rotation needed event", "domain", domain.Domain)
			}
		}
	}

	return nil
}

// checkBlocklists checks all active IPs against DNS blocklists.
func (s *Scheduler) checkBlocklists(ctx context.Context) error {
	log := util.Log(ctx)

	ips, err := s.ipRepo.GetAllBy(ctx, map[string]any{fieldState: models.StateActive}, 0, 0)
	if err != nil {
		return fmt.Errorf("list active IPs: %w", err)
	}

	for _, ip := range ips {
		results, checkErr := blocklist.CheckIP(ctx, ip.IP, blocklist.DefaultBlocklists)
		if checkErr != nil {
			log.WithError(checkErr).Error("blocklist check failed", "ip", ip.IP)
			continue
		}
		if blocklist.IsListed(results) {
			listed := blocklist.ListedOn(results)
			log.Warn("IP listed on blocklist", "ip", ip.IP, "lists", listed)
		}
	}

	return nil
}

// createPartitions creates time-range partitions for telemetry tables.
func (s *Scheduler) createPartitions(ctx context.Context) error {
	db := s.dbPool.DB(ctx, false)
	now := time.Now().UTC()

	tables := []struct {
		name string
		col  string
	}{
		{"delivery_events", "timestamp"},
		{"complaint_events", "timestamp"},
		{"dmarc_records", "received_at"},
		{"reputation_snapshots", "computed_at"},
		{"policy_decisions", "fired_at"},
	}

	// Create partitions for current month and next month
	for _, offset := range []int{0, 1} {
		month := now.AddDate(0, offset, 0)
		start := time.Date(month.Year(), month.Month(), 1, 0, 0, 0, 0, time.UTC)
		end := start.AddDate(0, 1, 0)

		for _, table := range tables {
			partName := fmt.Sprintf("%s_y%dm%02d", table.name, start.Year(), start.Month())
			sql := fmt.Sprintf(
				"CREATE TABLE IF NOT EXISTS %s PARTITION OF %s FOR VALUES FROM ('%s') TO ('%s')",
				partName, table.name, start.Format(time.RFC3339), end.Format(time.RFC3339),
			)
			if err := db.Exec(sql).Error; err != nil {
				util.Log(ctx).WithError(err).Error("create partition failed",
					"partition", partName, "table", table.name)
			}
		}
	}

	return nil
}

// detectStaleNodes flags MTA nodes that haven't sent a heartbeat recently.
func (s *Scheduler) detectStaleNodes(ctx context.Context) error {
	log := util.Log(ctx)

	nodes, err := s.nodeRepo.GetAllBy(ctx, map[string]any{fieldState: models.StateActive}, 0, 0)
	if err != nil {
		return fmt.Errorf("list active nodes: %w", err)
	}

	staleThreshold := time.Now().Add(-staleNodeThreshold)
	for _, node := range nodes {
		if node.LastSeen != nil && node.LastSeen.Before(staleThreshold) {
			log.Warn("stale MTA node detected",
				"node_id", node.GetID(),
				"hostname", node.Hostname,
				"last_seen", node.LastSeen,
			)
		}
	}

	return nil
}

// advanceWarmupPlans checks health gates and advances active warmup plans.
func (s *Scheduler) advanceWarmupPlans(ctx context.Context) error {
	log := util.Log(ctx)

	plans, err := s.warmupRepo.GetAllBy(ctx, map[string]any{fieldState: models.StateActive}, 0, 0)
	if err != nil {
		return fmt.Errorf("list active warmup plans: %w", err)
	}

	for _, plan := range plans {
		if advanceErr := s.warmupMgr.AdvanceDay(ctx, plan.GetID()); advanceErr != nil {
			log.WithError(advanceErr).Warn("warmup advance failed", "plan_id", plan.GetID())
		}
	}

	return nil
}
