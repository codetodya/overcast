// Package db provides database initialization and migration utilities.
package db

import (
	"embed"
	"fmt"
	"io/fs"
	"log"

	"github.com/golang-migrate/migrate/v4"
	_ "github.com/golang-migrate/migrate/v4/database/pgx/v5"
	"github.com/golang-migrate/migrate/v4/source/iofs"
)

//go:embed migrations/*.sql
var migrationsFS embed.FS

// NewMigrate creates a new migrate instance for the given DSN.
func NewMigrate(dsn string) (*migrate.Migrate, error) {
	subFS, err := fs.Sub(migrationsFS, "migrations")
	if err != nil {
		return nil, fmt.Errorf("failed to create sub filesystem: %w", err)
	}

	source, err := iofs.New(subFS, ".")
	if err != nil {
		return nil, fmt.Errorf("failed to create migration source: %w", err)
	}

	dbURL := convertToPgx5URL(dsn)

	m, err := migrate.NewWithSourceInstance("iofs", source, dbURL)
	if err != nil {
		return nil, fmt.Errorf("failed to create migrate instance: %w", err)
	}

	return m, nil
}

// RunMigrations applies all pending database migrations.
// The dsn must be a valid PostgreSQL connection string.
func RunMigrations(dsn string) error {
	m, err := NewMigrate(dsn)
	if err != nil {
		return err
	}
	defer m.Close()

	if err := m.Up(); err != nil && err != migrate.ErrNoChange {
		return fmt.Errorf("migration failed: %w", err)
	}

	version, dirty, _ := m.Version()
	log.Printf("Migrations complete: version=%d dirty=%v", version, dirty)
	return nil
}

// convertToPgx5URL replaces "postgres://" or "postgresql://" with "pgx5://"
// so golang-migrate uses the pgx v5 database driver.
func convertToPgx5URL(dsn string) string {
	if len(dsn) > 13 && dsn[:13] == "postgresql://" {
		return "pgx5://" + dsn[13:]
	}
	if len(dsn) > 11 && dsn[:11] == "postgres://" {
		return "pgx5://" + dsn[11:]
	}
	return dsn
}
