class WorkrsEdge < Formula
  desc "EU Edge Platform CLI - Build and deploy workers"
  homepage "https://workrs.eu"
  version "0.4.1"
  license "MIT"

  on_macos do
    on_intel do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.4.1/workrs-edge-x86_64-apple-darwin.tar.gz"
sha256 "15a214464cb02519a59cbc954a4232e3426e667f2788fab412d7f5a2239d39ad"
    end
    on_arm do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.4.1/workrs-edge-aarch64-apple-darwin.tar.gz"
sha256 "48e45d133e920dcfb96e079ee6884168a38c9c5fa8720bd3907a011a1594f98c"
    end
  end

  on_linux do
    on_intel do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.4.1/workrs-edge-x86_64-unknown-linux-gnu.tar.gz"
sha256 "76cc1aa2d766c1f70a9ee09b865b7742b028413d927b5e171e9fa9cacd3f3424"
    end
    on_arm do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.4.1/workrs-edge-aarch64-unknown-linux-gnu.tar.gz"
sha256 "93035d3aa97947b87473c7ce1237b22e3b05a59351a36cce04c442e52611a4ed"
    end
  end

  def install
    bin.install "workrs-edge"
  end

  test do
    assert_match version.to_s, shell_output("\#{bin}/workrs-edge --version")
  end
end
