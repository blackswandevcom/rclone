package keyring

import (
	"testing"

	gokeyring "github.com/zalando/go-keyring"

	"github.com/blackswandevcom/rclone/core/internal/names"
)

func TestPassphraseSurvivesRename(t *testing.T) {
	gokeyring.MockInit()
	if err := gokeyring.Set(names.OldApp, account, "secret"); err != nil {
		t.Fatal(err)
	}
	for range 2 {
		pw, _, err := Source{Dir: t.TempDir()}.Passphrase()
		if err != nil || pw != "secret" {
			t.Fatalf("got %q, %v", pw, err)
		}
	}
	if _, err := gokeyring.Get(names.OldApp, account); err == nil {
		t.Error("the old entry should be gone")
	}
}
