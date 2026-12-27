package paths

import (
	"os"
	"path/filepath"
	"testing"
)

func TestDirInKeepsOldFolder(t *testing.T) {
	base := t.TempDir()
	if got := dirIn(base); got != filepath.Join(base, "bsrclone") {
		t.Errorf("fresh install: %s", got)
	}
	old := filepath.Join(base, "pdrclone")
	if err := os.Mkdir(old, 0o700); err != nil {
		t.Fatal(err)
	}
	if got := dirIn(base); got != old {
		t.Errorf("upgrade must keep %s, got %s", old, got)
	}
	if err := os.Mkdir(filepath.Join(base, "bsrclone"), 0o700); err != nil {
		t.Fatal(err)
	}
	if got := dirIn(base); got != filepath.Join(base, "bsrclone") {
		t.Errorf("new folder wins: %s", got)
	}
}
