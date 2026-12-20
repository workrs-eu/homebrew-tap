class WorkrsEdge < Formula
  desc "EU Edge Platform CLI - Build and deploy workers"
  homepage "https://workrs.eu"
  version "0.3.0"
  license "MIT"

  on_macos do
    on_intel do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.3.0/workrs-edge-x86_64-apple-darwin.tar.gz"
sha256 "5659c2046b8038ac4194f2077dda125a34adbb93dcdbe146769faa265dbaa84f"
    end
    on_arm do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.3.0/workrs-edge-aarch64-apple-darwin.tar.gz"
sha256 "af67c98d8fc887fffbe8b0c19c88f8260eff7ba4111c64547a066a74339459a0"
    end
  end

  on_linux do
    on_intel do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.3.0/workrs-edge-x86_64-unknown-linux-gnu.tar.gz"
sha256 "0e71466f97a2306895e82e1b668c03e671fed71c59fe1362889396a51fbfb0a2"
    end
    on_arm do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.3.0/workrs-edge-aarch64-unknown-linux-gnu.tar.gz"
sha256 "3929c74e3612da286710c862f0e69dd07d21b444772b58873e695a371cacee22"
    end
  end

  def install
    bin.install "workrs-edge"
  end

  test do
    assert_match version.to_s, shell_output("\#{bin}/workrs-edge --version")
  end
end
