package repository

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/stretchr/testify/require"
)

func TestMigrationDirs(t *testing.T) {
	t.Parallel()

	write := func(t *testing.T, path string) {
		t.Helper()
		require.NoError(t, os.MkdirAll(filepath.Dir(path), 0o755))
		require.NoError(t, os.WriteFile(path, []byte("SELECT 1;"), 0o600))
	}

	t.Run("root with numbered subdirectories", func(t *testing.T) {
		t.Parallel()
		root := t.TempDir()
		write(t, filepath.Join(root, "0002", "b.sql"))
		write(t, filepath.Join(root, "0001", "a.sql"))
		write(t, filepath.Join(root, "0010", "c.sql"))
		require.NoError(t, os.WriteFile(filepath.Join(root, "README"), nil, 0o600))

		dirs, err := migrationDirs(root)
		require.NoError(t, err)
		require.Equal(t, []string{
			filepath.Join(root, "0001"), filepath.Join(root, "0002"), filepath.Join(root, "0010"),
		}, dirs)
	})

	t.Run("leaf directory holding sql files", func(t *testing.T) {
		t.Parallel()
		leaf := filepath.Join(t.TempDir(), "0001")
		write(t, filepath.Join(leaf, "a.sql"))

		dirs, err := migrationDirs(leaf)
		require.NoError(t, err)
		require.Equal(t, []string{leaf}, dirs)
	})

	t.Run("missing directory", func(t *testing.T) {
		t.Parallel()
		absent := filepath.Join(t.TempDir(), "absent")
		dirs, err := migrationDirs(absent)
		require.NoError(t, err)
		require.Equal(t, []string{absent}, dirs, "AutoMigrate still runs; frame finds no SQL files")
	})
}
