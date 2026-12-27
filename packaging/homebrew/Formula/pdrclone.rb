class Pdrclone < Formula
  desc "Sync daemon and CLI for BlackSwanDev rClone, powered by rclone"
  homepage "https://blackswandev.com/rclone/"
  version "1.0.0-beta.17"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/pdrclone_#{version}_darwin_arm64.tar.gz"
      sha256 "c6d1db80579d5794d030056a46f4abe00af41af9ea479acba91a86e2128ca276"
    end
    on_intel do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/pdrclone_#{version}_darwin_amd64.tar.gz"
      sha256 "a83d803548839d53a151f886ff795cfc966d569240891d983644025c29f22d7a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/pdrclone_#{version}_linux_arm64.tar.gz"
      sha256 "2c70f28b876709dd36c24fe326d3239e2f3047f91160138c76e6890625195158"
    end
    on_intel do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/pdrclone_#{version}_linux_amd64.tar.gz"
      sha256 "cd2fd055c499e58f68cbe577d05d01c9bb8fce5b05cdd698481444b1f597ccd7"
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
