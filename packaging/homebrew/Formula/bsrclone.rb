class Bsrclone < Formula
  desc "Sync daemon and CLI for BlackSwanDev rClone, powered by rclone"
  homepage "https://blackswandev.com/rclone/"
  version "1.0.0-beta.20"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/bsrclone_#{version}_darwin_arm64.tar.gz"
      sha256 "c358e29c55813489a8d6a224f0eb6115c5365af4a3c0953bf694bfd5b5aba6c9"
    end
    on_intel do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/bsrclone_#{version}_darwin_amd64.tar.gz"
      sha256 "2c9128764750606f94a18bc8b933428cb2822e36129b0fce88b1eaae01669382"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/bsrclone_#{version}_linux_arm64.tar.gz"
      sha256 "27806a8633699536143fb65abe304a2d87a8c955cbbcea92b475461bb3969915"
    end
    on_intel do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/bsrclone_#{version}_linux_amd64.tar.gz"
      sha256 "6345d82f04e01bab8314791b3650279696e5b94d8fa3f887a751e852daa129f2"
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
