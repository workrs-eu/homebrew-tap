class WorkrsEdge < Formula
  desc "EU Edge Platform CLI - Build and deploy workers"
  homepage "https://workrs.eu"
  version "0.4.2"
  license "MIT"

  on_macos do
    on_intel do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.4.2/workrs-edge-x86_64-apple-darwin.tar.gz"
sha256 "c18fa7dd611ca7d231b9f24c81a1d5dffbf268a4fc75c84c184d2062e01c9339"
    end
    on_arm do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.4.2/workrs-edge-aarch64-apple-darwin.tar.gz"
sha256 "6ceac676c28319b8a2bdc6d9b13af6c713784f849e55623b459994609fd55ca5"
    end
  end

  on_linux do
    on_intel do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.4.2/workrs-edge-x86_64-unknown-linux-gnu.tar.gz"
sha256 "e02cd986840303e7e12522dc6fd59dc064831c702613da0cb0465c01a280a1bc"
    end
    on_arm do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.4.2/workrs-edge-aarch64-unknown-linux-gnu.tar.gz"
sha256 "3ea7a7c633458b6502bfd21fe910ad36c6ef3bef4abde45705d8f3452918658a"
    end
  end

  def install
    bin.install "workrs-edge"
  end

  test do
    assert_match version.to_s, shell_output("\#{bin}/workrs-edge --version")
  end
end
