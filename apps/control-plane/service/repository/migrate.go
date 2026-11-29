package repository

import (
	"context"
	"errors"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"sort"

	"github.com/pitabwire/frame/v3/datastore"

	"github.com/stawilabs/fort/apps/control-plane/service/models"
)

// Migrate builds the schema from the models.
//
//  1. GORM AutoMigrates the core entity models, and frame installs its tenancy
//     RLS policy on each.
//  2. The first SQL directory (0001) creates what GORM cannot: the telemetry
//     tables partitioned by range, their indexes, and indexes over BaseModel
//     columns.
//  3. The telemetry models are then AutoMigrated too. This adds any model
//     column the SQL lacks, and frame installs the same tenancy policy on
//     them as on every other table.
//  4. The remaining directories hold data migrations (backfills), not schema.
//
// migrationPath is either one directory of .sql files or the migrations root
// holding numbered subdirectories (0001, 0005, ...), which are applied in
// lexicographic order. Frame records applied files, so re-running is safe.
func Migrate(ctx context.Context, dbManager datastore.Manager, migrationPath string) error {
	dbPool := dbManager.GetPool(ctx, datastore.DefaultMigrationPoolName)

	dirs, err := migrationDirs(migrationPath)
	if err != nil {
		return err
	}

	for i, dir := range dirs {
		var entities []any
		if i == 0 {
			entities = coreModels()
		}
		if migErr := dbManager.Migrate(ctx, dbPool, dir, entities...); migErr != nil {
			return fmt.Errorf("migrate %s: %w", dir, migErr)
		}
		if i == 0 {
			// The partitioned telemetry tables exist now; AutoMigrate their
			// models (dir is already applied, so its SQL is not re-run).
			if migErr := dbManager.Migrate(ctx, dbPool, dir, telemetryModels()...); migErr != nil {
				return fmt.Errorf("migrate telemetry models: %w", migErr)
			}
		}
	}
	return nil
}

func coreModels() []any {
	return []any{
		&models.SendingDomain{}, &models.DKIMKey{}, &models.IPPool{}, &models.IPAddress{},
		&models.MTANode{}, &models.Policy{}, &models.WarmupPlan{}, &models.DNSProvider{},
		&models.Suppression{}, &models.Tenant{}, &models.MailMessage{}, &models.MessageAttachment{},
	}
}

// telemetryModels are the range-partitioned tables 0001 creates.
func telemetryModels() []any {
	return []any{
		&models.DeliveryEvent{}, &models.ComplaintEvent{}, &models.DMARCRecord{},
		&models.ReputationSnapshot{}, &models.PolicyDecision{},
	}
}

// migrationDirs resolves migrationPath to the directories to apply: the path
// itself when it holds .sql files or does not exist, otherwise its
// subdirectories in lexicographic order.
func migrationDirs(migrationPath string) ([]string, error) {
	entries, err := os.ReadDir(migrationPath)
	if errors.Is(err, fs.ErrNotExist) {
		return []string{migrationPath}, nil
	}
	if err != nil {
		return nil, fmt.Errorf("read migration path %s: %w", migrationPath, err)
	}

	var dirs []string
	for _, entry := range entries {
		if !entry.IsDir() && filepath.Ext(entry.Name()) == ".sql" {
			return []string{migrationPath}, nil
		}
		if entry.IsDir() {
			dirs = append(dirs, filepath.Join(migrationPath, entry.Name()))
		}
	}
	if len(dirs) == 0 {
		return []string{migrationPath}, nil
	}
	sort.Strings(dirs)
	return dirs, nil
}
