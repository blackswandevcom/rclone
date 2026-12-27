class Pdrclone < Formula
  desc "Sync daemon and CLI for BlackSwanDev rClone, powered by rclone"
  homepage "https://pigment.dev/products/rclone/"
  version "1.0.0-beta.16"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/pdrclone_#{version}_darwin_arm64.tar.gz"
      sha256 "715ba9d09bee70c504c14555453d24facb2913475be61ba8bda6dd24846bfd27"
    end
    on_intel do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/pdrclone_#{version}_darwin_amd64.tar.gz"
      sha256 "e3f69045211ab1a72cdbd8963fd6231898b639dede9a00dfb91504d06cb777f6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/pdrclone_#{version}_linux_arm64.tar.gz"
      sha256 "9ce1dd3803a95119c3425b5ca41831970dff9c2683d9a8b27f3c56cb636156e0"
    end
    on_intel do
      url "https://github.com/blackswandevcom/rclone/releases/download/v#{version}/pdrclone_#{version}_linux_amd64.tar.gz"
      sha256 "7f04b35458543308ac951ab398a7e24008a874da187dc5d3e6c02c73be816a3b"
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
        brew services start blackswandevcom/cli/pdrclone

      Or let the CLI install a LaunchAgent (macOS) or systemd user unit (Linux):
        pdrclone daemon install

      Use only one of these, not both.

      Help: https://pigment.dev/docs/rclone/
    EOS
  end

  test do
    system bin/"pdrclone", "--version"
    assert_match version.to_s, shell_output("#{bin}/pdrclone --version")
  end
end
