package repository

import (
	"context"

	"github.com/pitabwire/frame/datastore"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/models"
)

// Migrate runs database migrations: first GORM AutoMigrate for core entity models,
// then applies SQL migration files from migrationPath for custom DDL (partitioned tables, indexes, etc.).
func Migrate(ctx context.Context, dbManager datastore.Manager, migrationPath string) error {
	dbPool := dbManager.GetPool(ctx, datastore.DefaultMigrationPoolName)

	return dbManager.Migrate(ctx, dbPool, migrationPath,
		&models.SendingDomain{}, &models.DKIMKey{}, &models.IPPool{}, &models.IPAddress{},
		&models.MTANode{}, &models.Policy{}, &models.WarmupPlan{}, &models.DNSProvider{},
		&models.Suppression{}, &models.Tenant{}, &models.MailMessage{}, &models.MessageAttachment{},
	)
}
