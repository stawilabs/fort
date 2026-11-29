package migrations_test

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/stretchr/testify/require"
)

// Frame records an applied migration by its file name, so a name reused in
// another numbered directory would be skipped as already applied.
func TestMigrationFileNamesAreUnique(t *testing.T) {
	t.Parallel()

	dirs, err := os.ReadDir(".")
	require.NoError(t, err)

	seen := map[string]string{}
	count := 0
	for _, dir := range dirs {
		if !dir.IsDir() {
			continue
		}
		files, readErr := filepath.Glob(filepath.Join(dir.Name(), "*.sql"))
		require.NoError(t, readErr)
		for _, file := range files {
			name := filepath.Base(file)
			if prev, dup := seen[name]; dup {
				t.Errorf("migration %s exists in both %s and %s", name, prev, dir.Name())
			}
			seen[name] = dir.Name()
			count++
		}
	}
	require.Positive(t, count, "no migrations found")
}
