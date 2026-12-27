class Pdrclone < Formula
  desc "Sync daemon and CLI for BlackSwanDev rClone, powered by rclone"
  homepage "https://blackswandev.com/rclone/"
  version "1.0.0-beta.18"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/pdrclone_#{version}_darwin_arm64.tar.gz"
      sha256 "fb058becfb9a30b84ddc2f7093b928d08f27ed4dc133cb4c5c6796297ce755b3"
    end
    on_intel do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/pdrclone_#{version}_darwin_amd64.tar.gz"
      sha256 "2ff265383020b39f94313e2659c46b3afd67e096645d7c81b34a2c2585034e68"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/pdrclone_#{version}_linux_arm64.tar.gz"
      sha256 "e570a55c6af34478e0c3878d3c08fe4cda81859d90730ad197b6f3600cb18645"
    end
    on_intel do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/pdrclone_#{version}_linux_amd64.tar.gz"
      sha256 "a0a0140195b6cb8d0376734cdb27779a69081139ad0fb174334e6bbab8038d66"
    end
  end

  livecheck do
    url :stable
    strategy :github_releases
  end

  def install
    bin.install "pdrclone", "pdrcloned"
  end

  service do
    run [opt_bin/"pdrcloned"]
    keep_alive true
    log_path var/"log/pdrcloned.log"
    error_log_path var/"log/pdrcloned.log"
  end

  def caveats
    <<~EOS
      To run the daemon in the background:
        brew services start amirhp-com/tap/pdrclone

      Or let the CLI install a LaunchAgent (macOS) or systemd user unit (Linux):
        pdrclone daemon install

      Use only one of these, not both.

      Help: https://blackswandev.com/rclone/docs/
    EOS
  end

  test do
    system bin/"pdrclone", "--version"
    assert_match version.to_s, shell_output("#{bin}/pdrclone --version")
  end
end
