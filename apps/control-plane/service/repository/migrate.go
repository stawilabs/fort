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

// Migrate runs database migrations: first GORM AutoMigrate for core entity
// models (frame installs its tenancy RLS policy on them), then the SQL
// migration files for custom DDL (partitioned tables, indexes, policies).
//
// migrationPath is either one directory of .sql files or the migrations root
// holding numbered subdirectories (0001, 0002, ...), which are applied in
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
			entities = []any{
				&models.SendingDomain{}, &models.DKIMKey{}, &models.IPPool{}, &models.IPAddress{},
				&models.MTANode{}, &models.Policy{}, &models.WarmupPlan{}, &models.DNSProvider{},
				&models.Suppression{}, &models.Tenant{}, &models.MailMessage{}, &models.MessageAttachment{},
			}
		}
		if migErr := dbManager.Migrate(ctx, dbPool, dir, entities...); migErr != nil {
			return fmt.Errorf("migrate %s: %w", dir, migErr)
		}
	}

	if err = BackfillTelemetryTenancy(ctx, dbPool); err != nil {
		return fmt.Errorf("migrate: %w", err)
	}
	return nil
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
