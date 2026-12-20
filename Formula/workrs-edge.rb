class WorkrsEdge < Formula
  desc "EU Edge Platform CLI - Build and deploy workers"
  homepage "https://workrs.eu"
  version "0.3.1"
  license "MIT"

  on_macos do
    on_intel do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.3.1/workrs-edge-x86_64-apple-darwin.tar.gz"
sha256 "b413266619db4fd95fa9e992e272ec0841f43fd0d80407baeefccf2567eb4e26"
    end
    on_arm do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.3.1/workrs-edge-aarch64-apple-darwin.tar.gz"
sha256 "fba6f973eea4df9bfbb94439ab76db5c042f2d9ef128e30780e1ed731e714d9b"
    end
  end

  on_linux do
    on_intel do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.3.1/workrs-edge-x86_64-unknown-linux-gnu.tar.gz"
sha256 "29690a15a874e150625cc99204c9d5d5019528c7aa1842a351d3197042aa019a"
    end
    on_arm do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.3.1/workrs-edge-aarch64-unknown-linux-gnu.tar.gz"
sha256 "1ca1d3a78048dbe8d1f1e6d102f49939d479f1d56e428fc9f8979e3e7de560b2"
    end
  end

  def install
    bin.install "workrs-edge"
  end

  test do
    assert_match version.to_s, shell_output("\#{bin}/workrs-edge --version")
  end
end
