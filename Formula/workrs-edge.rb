class WorkrsEdge < Formula
  desc "EU Edge Platform CLI - Build and deploy workers"
  homepage "https://workrs.eu"
  version "0.4.0"
  license "MIT"

  on_macos do
    on_intel do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.4.0/workrs-edge-x86_64-apple-darwin.tar.gz"
sha256 "c0b0ac21d0afd1bcf51bee03b411fdbf3f502824f68f0f2cdd425404e25d4d20"
    end
    on_arm do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.4.0/workrs-edge-aarch64-apple-darwin.tar.gz"
sha256 "a7f7d0ecb6301996212574143ddc138c233869fe2135a2edd34342e8903b4017"
    end
  end

  on_linux do
    on_intel do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.4.0/workrs-edge-x86_64-unknown-linux-gnu.tar.gz"
sha256 "80e8a73be185e8d14b2ce2d45532fa39dd5418b89eebba306c13c879b5f4cd87"
    end
    on_arm do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.4.0/workrs-edge-aarch64-unknown-linux-gnu.tar.gz"
sha256 "f8711532511b93b7ef8ea33a63907e281f9e4d4847cf775545aaaedcf6dcc16e"
    end
  end

  def install
    bin.install "workrs-edge"
  end

  test do
    assert_match version.to_s, shell_output("\#{bin}/workrs-edge --version")
  end
end
