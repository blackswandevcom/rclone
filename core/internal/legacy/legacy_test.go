package legacy

import (
	"net"
	"os"
	"path/filepath"
	"runtime"
	"testing"
	"time"

	"github.com/blackswandevcom/rclone/core/internal/names"
	"github.com/blackswandevcom/rclone/core/internal/paths"
)

func setup(t *testing.T) (old, cur string, p paths.Paths) {
	t.Helper()
	stopped := unregister
	unregister = func() {}
	t.Cleanup(func() { unregister = stopped })
	base, err := os.MkdirTemp("", "bsr") // short: socket paths are limited to ~100 bytes
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = os.RemoveAll(base) })
	new := names.App
	if runtime.GOOS == "linux" {
		new = names.Command
	}
	old, cur = filepath.Join(base, oldName()), filepath.Join(base, new)
	return old, cur, paths.Paths{ConfigDir: cur, DataDir: cur, Socket: filepath.Join(cur, "daemon.sock")}
}

func write(t *testing.T, dir string, files ...string) {
	t.Helper()
	if err := os.MkdirAll(dir, 0o700); err != nil {
		t.Fatal(err)
	}
	for _, f := range files {
		if err := os.WriteFile(filepath.Join(dir, f), []byte(f), 0o600); err != nil {
			t.Fatal(err)
		}
	}
}

func content(p string) string { b, _ := os.ReadFile(p); return string(b) }

func TestMigrateMovesEverything(t *testing.T) {
	old, cur, p := setup(t)
	db := names.OldCommand + ".db"
	write(t, old, "jobs.json", "rclone.conf", db, db+"-wal", db+"-shm")
	write(t, cur) // an empty new folder must not stop it
	for range 2 { // running it again changes nothing
		if err := Migrate(p); err != nil {
			t.Fatal(err)
		}
	}
	for f, want := range map[string]string{"jobs.json": "jobs.json", "rclone.conf": "rclone.conf", names.Database: db, names.Database + "-wal": db + "-wal", names.Database + "-shm": db + "-shm"} {
		if got := content(filepath.Join(cur, f)); got != want {
			t.Errorf("%s: got %q, want %q", f, got, want)
		}
	}
	if isDir(old) {
		t.Error("old folder is still there")
	}
}

func TestMigrateKeepsNewData(t *testing.T) {
	old, cur, p := setup(t)
	write(t, old, "jobs.json", "accounts.json")
	write(t, cur, "jobs.json")
	if err := Migrate(p); err != nil {
		t.Fatal(err)
	}
	if !isDir(old) || content(filepath.Join(cur, "accounts.json")) != "" {
		t.Error("folders already in use must not be touched")
	}
}

func TestMigrateSkipsOverride(t *testing.T) {
	old, _, p := setup(t)
	write(t, old, "jobs.json")
	p.Override = true
	if err := Migrate(p); err != nil || !isDir(old) {
		t.Errorf("a custom data folder must not trigger the move: %v", err)
	}
}

// BSR_OLD_DAEMON=<path to an early beta's daemon> checks the hand-over from a
// daemon that is still running.
func TestMigrateStopsRunningDaemon(t *testing.T) {
	bin := os.Getenv("BSR_OLD_DAEMON")
	if bin == "" || runtime.GOOS != "darwin" {
		t.Skip("BSR_OLD_DAEMON not set")
	}
	old, cur, p := setup(t)
	write(t, old)
	proc, err := os.StartProcess(bin, []string{bin, "--demo", "--home", old}, &os.ProcAttr{Env: os.Environ()})
	if err != nil {
		t.Fatal(err)
	}
	defer func() { _ = proc.Kill() }()
	go func() { _, _ = proc.Wait() }()
	sock := filepath.Join(old, "daemon.sock")
	for range 100 {
		if c, err := net.Dial("unix", sock); err == nil {
			_ = c.Close()
			break
		}
		time.Sleep(100 * time.Millisecond)
	}
	if err := Migrate(p); err != nil {
		t.Fatal(err)
	}
	if _, err := net.Dial("unix", sock); err == nil {
		t.Error("old daemon still answers")
	}
	for _, f := range []string{"jobs.json", names.Database} {
		if fi, err := os.Stat(filepath.Join(cur, f)); err != nil || fi.Size() == 0 {
			t.Errorf("%s did not move: %v", f, err)
		}
	}
	if isDir(old) {
		t.Error("old folder is still there")
	}
}
