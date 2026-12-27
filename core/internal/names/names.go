// Package names holds the product's names on disk and in the OS.
package names

const (
	App        = "BlackSwanDev rClone"            // data folder (macOS, Windows), keyring service
	Command    = "bsrclone"                       // CLI; the daemon adds a "d"
	Label      = "com.blackswandev.rclone.daemon" // launchd label
	Database   = "bsrclone.db"
	ArchiveDir = ".bsrclone-archive"
)

// Names used by early betas; only read to carry their data over.
const (
	OldApp        = "PigmentDev rClone"
	OldCommand    = "pdrclone"
	OldLabel      = "com.pigmentdev.rclone.daemon"
	OldArchiveDir = ".pdrclone-archive"
)
