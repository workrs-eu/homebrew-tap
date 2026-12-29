class WorkrsEdge < Formula
  desc "EU Edge Platform CLI - Build and deploy workers"
  homepage "https://workrs.eu"
  version "0.3.2"
  license "MIT"

  on_macos do
    on_intel do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.3.2/workrs-edge-x86_64-apple-darwin.tar.gz"
sha256 "99740a950d281f1d63be772a5b5724664e459272a959752a966b3b48c9598f53"
    end
    on_arm do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.3.2/workrs-edge-aarch64-apple-darwin.tar.gz"
sha256 "b31b389227de301d042c8dff01fa3080bb925875994dae8bd936a4de771172fb"
    end
  end

  on_linux do
    on_intel do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.3.2/workrs-edge-x86_64-unknown-linux-gnu.tar.gz"
sha256 "a3966b94d438e6979c44d5b1d796b90b929a64239edbb5b7a9a1072512ab26ac"
    end
    on_arm do
url "https://github.com/workrs-eu/homebrew-tap/releases/download/v0.3.2/workrs-edge-aarch64-unknown-linux-gnu.tar.gz"
sha256 "bc715b0cbdf985abb5c2ffd5a41fb252080cb4e9231d4819325cb79ee20282df"
    end
  end

  def install
    bin.install "workrs-edge"
  end

  test do
    assert_match version.to_s, shell_output("\#{bin}/workrs-edge --version")
  end
end
