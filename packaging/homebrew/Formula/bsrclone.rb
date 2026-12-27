class Bsrclone < Formula
  desc "Sync daemon and CLI for BlackSwanDev rClone, powered by rclone"
  homepage "https://blackswandev.com/rclone/"
  version "1.0.0-beta.19"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/bsrclone_#{version}_darwin_arm64.tar.gz"
      sha256 "cb531e4b971eb7695ea375b55f398769955e26f79a90036565b2ed5d2f223260"
    end
    on_intel do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/bsrclone_#{version}_darwin_amd64.tar.gz"
      sha256 "255c77a3118b238d3c9fb9ad003faf2e1dcfc37585c0712966f449ba2f6eee65"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/bsrclone_#{version}_linux_arm64.tar.gz"
      sha256 "78162607bb15335961ec198a29627f5fbb8dcd75edc991e6fd986cc207db3d6a"
    end
    on_intel do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/bsrclone_#{version}_linux_amd64.tar.gz"
      sha256 "8701c633d324c08c8b1dd662d2149f4c5eda58dc2aa15cd5c9a82dafd1854c18"
    end
  end

  livecheck do
    url :stable
    strategy :github_releases
  end

  def install
    bin.install "bsrclone", "bsrcloned"
  end

  service do
    run [opt_bin/"bsrcloned"]
    keep_alive true
    log_path var/"log/bsrcloned.log"
    error_log_path var/"log/bsrcloned.log"
  end

  def caveats
    <<~EOS
      To run the daemon in the background:
        brew services start amirhp-com/tap/bsrclone

      Or let the CLI install a LaunchAgent (macOS) or systemd user unit (Linux):
        bsrclone daemon install

      Use only one of these, not both.

      Help: https://blackswandev.com/rclone/docs/
    EOS
  end

  test do
    system bin/"bsrclone", "--version"
    assert_match version.to_s, shell_output("#{bin}/bsrclone --version")
  end
end
