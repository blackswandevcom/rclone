cask "rclone" do
  version "1.0.0-beta.20"
  sha256 "0e65cd9c73826b53459dc37a1d48da055775afe9a004b333b70dbf3ea4a65199"

  url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/BlackSwanDev-rClone.dmg"
  name "BlackSwanDev rClone"
  desc "Sync Mac folders with Google Drive, OneDrive, Dropbox, S3 and more, powered by rclone"
  homepage "https://blackswandev.com/rclone/"

  livecheck do
    url :url
    strategy :github_releases
  end

  depends_on macos: :sonoma
  depends_on arch: :arm64

  app "BlackSwanDev-rClone.app"
  binary "#{appdir}/BlackSwanDev-rClone.app/Contents/MacOS/bsrclone"

  uninstall quit:      "com.blackswandev.rclone",
            launchctl: "com.blackswandev.rclone.daemon"

  zap trash: [
    "~/Library/Application Support/BlackSwanDev rClone",
    "~/Library/Caches/com.blackswandev.rclone*",
    "~/Library/HTTPStorages/com.blackswandev.rclone*",
    "~/Library/LaunchAgents/com.blackswandev.rclone*.plist",
    "~/Library/Logs/BlackSwanDev rClone",
    "~/Library/Preferences/com.blackswandev.rclone*.plist",
    "~/Library/Saved Application State/com.blackswandev.rclone.savedState",
  ]

  caveats <<~EOS
    BlackSwanDev rClone is not signed with an Apple Developer ID yet.
    If macOS says the app "is damaged" or "can't be opened", run:

      xattr -dr com.apple.quarantine "#{appdir}/BlackSwanDev-rClone.app"

    Or open System Settings > Privacy & Security and click "Open Anyway".

    The sync credentials passphrase is stored in your login Keychain.
    `brew uninstall --zap` does not remove that Keychain item; delete it
    in Keychain Access if you no longer need it.

    Help: https://blackswandev.com/rclone/docs/
  EOS
end
