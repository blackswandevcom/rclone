cask "rclone" do
  version "1.0.0-beta.16"
  sha256 "cbeadf8e6b99e197b396b58a8bfdb2ccc3b6bb645c409aace8b5d3589927d136"

  url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/BlackSwanDev-rClone.dmg"
  name "BlackSwanDev rClone"
  desc "Sync Mac folders with Google Drive, OneDrive, Dropbox, S3 and more, powered by rclone"
  homepage "https://pigment.dev/products/rclone/"

  livecheck do
    url :url
    strategy :github_releases
  end

  depends_on macos: :sonoma
  depends_on arch: :arm64

  app "BlackSwanDev rClone.app"
  binary "#{appdir}/BlackSwanDev rClone.app/Contents/MacOS/pdrclone"

  uninstall quit:      "com.pigmentdev.rclone",
            launchctl: "com.pigmentdev.rclone.daemon"

  zap trash: [
    "~/Library/Application Support/PigmentDev rClone",
    "~/Library/Caches/com.pigmentdev.rclone*",
    "~/Library/HTTPStorages/com.pigmentdev.rclone*",
    "~/Library/LaunchAgents/com.pigmentdev.rclone*.plist",
    "~/Library/Logs/PigmentDev rClone",
    "~/Library/Preferences/com.pigmentdev.rclone*.plist",
    "~/Library/Saved Application State/com.pigmentdev.rclone.savedState",
  ]

  caveats <<~EOS
    BlackSwanDev rClone is not signed with an Apple Developer ID yet.
    If macOS says the app "is damaged" or "can't be opened", run:

      xattr -dr com.apple.quarantine "#{appdir}/BlackSwanDev rClone.app"

    Or open System Settings > Privacy & Security and click "Open Anyway".

    The sync credentials passphrase is stored in your login Keychain.
    `brew uninstall --zap` does not remove that Keychain item; delete it
    in Keychain Access if you no longer need it.

    Help: https://pigment.dev/docs/rclone/
  EOS
end
