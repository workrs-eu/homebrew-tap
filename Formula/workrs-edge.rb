class WorkrsEdge < Formula
  desc "EU Edge Platform CLI - Build and deploy workers"
  homepage "https://workrs.eu"
  version "0.5.0"
  license "MIT"

  on_macos do
    on_intel do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.5.0/workrs-edge-x86_64-apple-darwin.tar.gz"
sha256 "0ad4bda9f2b268ce4497539370b5e232b3fd58bcf31babd6316fdab4dd42c3c9"
    end
    on_arm do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.5.0/workrs-edge-aarch64-apple-darwin.tar.gz"
sha256 "7432e99667dd7bcb65595b6ef39586b671915dfe7eb3461142eecd278cb79aaf"
    end
  end

  on_linux do
    on_intel do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.5.0/workrs-edge-x86_64-unknown-linux-gnu.tar.gz"
sha256 "eced5af4dc613ee07bc1ca2f77ebc8086331c6eb90899a293a720ceb44664543"
    end
    on_arm do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.5.0/workrs-edge-aarch64-unknown-linux-gnu.tar.gz"
sha256 "e5d2e8fbb4cdb80c76c9716fa1a038f79449d5de9318927b4cdbfaffcb4e4424"
    end
  end

  def install
    bin.install "workrs-edge"
  end

  test do
    assert_match version.to_s, shell_output("\#{bin}/workrs-edge --version")
  end
end
