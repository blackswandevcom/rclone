// Package legacy moves the data of early betas to the current names. It is the
// only place that knows the earlier names; delete it when nobody upgrades from
// those betas any more.
package legacy

import (
	"context"
	"errors"
	"fmt"
	"io/fs"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"time"

	"github.com/blackswandevcom/rclone/core/internal/client"
	"github.com/blackswandevcom/rclone/core/internal/names"
	"github.com/blackswandevcom/rclone/core/internal/paths"
)

// Migrate stops an early beta's daemon and renames its data folders. It does
// nothing when there is no old data, or when the new folders are in use.
func Migrate(p paths.Paths) error {
	if p.Override {
		return nil
	}
	type move struct{ from, to string }
	var moves []move
	for _, to := range []string{p.DataDir, p.ConfigDir} {
		m := move{filepath.Join(filepath.Dir(to), oldName()), to}
		if len(moves) == 1 && moves[0] == m {
			continue
		}
		if isDir(m.from) && emptyOrMissing(m.to) {
			moves = append(moves, m)
		}
	}
	if len(moves) == 0 {
		return nil
	}
	if err := stopOld(oldSocket(p)); err != nil {
		return err
	}
	for _, m := range moves {
		if err := moveDir(m.from, m.to); err != nil {
			return err
		}
	}
	return nil
}

func oldName() string {
	if runtime.GOOS == "linux" {
		return names.OldCommand
	}
	return names.OldApp
}

func oldSocket(p paths.Paths) string {
	if runtime.GOOS == "darwin" {
		return filepath.Join(filepath.Dir(p.DataDir), names.OldApp, "daemon.sock")
	}
	return strings.Replace(p.Socket, names.Command, names.OldCommand, 1)
}

// moveDir renames the database first, so a folder under its new name is always
// complete. Every step may already have been done by an interrupted run.
func moveDir(from, to string) error {
	for _, ext := range []string{"", "-wal", "-shm"} {
		err := os.Rename(filepath.Join(from, names.OldCommand+".db"+ext), filepath.Join(from, names.Database+ext))
		if err != nil && !errors.Is(err, fs.ErrNotExist) {
			return fmt.Errorf("move old data: %w", err)
		}
	}
	_ = os.Remove(to) // only succeeds on an empty folder
	if err := os.Rename(from, to); err != nil && !errors.Is(err, fs.ErrNotExist) {
		return fmt.Errorf("move old data: %w", err)
	}
	return nil
}

// unregister removes the old login service, which would restart the daemon.
var unregister = func() {
	switch runtime.GOOS {
	case "darwin":
		_ = exec.Command("launchctl", "bootout", fmt.Sprintf("gui/%d/%s", os.Getuid(), names.OldLabel)).Run()
		if home, err := os.UserHomeDir(); err == nil {
			_ = os.Remove(filepath.Join(home, "Library", "LaunchAgents", names.OldLabel+".plist"))
		}
	case "linux":
		_ = exec.Command("systemctl", "--user", "disable", "--now", names.OldCommand+"d.service").Run()
	case "windows":
		_ = exec.Command("schtasks", "/Delete", "/F", "/TN", names.OldApp+" daemon").Run()
	}
}

func stopOld(socket string) error {
	unregister()
	for i := range 40 {
		ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
		c, err := client.Dial(ctx, socket, "upgrade")
		if err != nil {
			cancel()
			return nil // nothing is listening
		}
		if i%10 == 0 {
			_ = c.Call(ctx, "daemon.shutdown", nil, nil)
		}
		_ = c.Close()
		cancel()
		time.Sleep(500 * time.Millisecond)
	}
	return errors.New("the sync service of the previous version is still running; quit it and try again")
}

func isDir(p string) bool {
	fi, err := os.Stat(p)
	return err == nil && fi.IsDir()
}

func emptyOrMissing(p string) bool {
	e, err := os.ReadDir(p)
	return errors.Is(err, fs.ErrNotExist) || (err == nil && len(e) == 0)
}
