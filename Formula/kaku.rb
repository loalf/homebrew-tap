# The Homebrew formula for kaku. Each release fills in its version and the
# checksums of its binaries, and writes it to loalf/homebrew-tap as
# Formula/kaku.rb (see .github/workflows/release.yml in loalf/kaku): edit it
# there, in loalf/kaku.
#
# It installs the release's binary, built for each platform, so installing
# doesn't compile anything; `--HEAD` builds master with Rust.
class Kaku < Formula
  desc "Render Penpot files and write, check and render .kaku drawings"
  homepage "https://github.com/loalf/kaku"
  license "MIT"

  head do
    url "https://github.com/loalf/kaku.git", branch: "master"
    depends_on "rust" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/loalf/kaku/releases/download/v0.4.0/kaku-aarch64-apple-darwin.tar.gz"
      sha256 "84b51c0f1b71484a237c5c5585012f197ecce10329956021d630c41e25852252"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.4.0/kaku-x86_64-apple-darwin.tar.gz"
      sha256 "d3b49cfbee39d97d12c48540fa9a9f540a5b9eec1beadf444189d64b4a81f398"
    end
  end

  # Static (musl) binaries, which run on any distribution.
  on_linux do
    on_arm do
      url "https://github.com/loalf/kaku/releases/download/v0.4.0/kaku-aarch64-unknown-linux-musl.tar.gz"
      sha256 "799e9ced6297d7772b43d6a62c5e51365c088850f60616f6612dd29eda73b3a2"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.4.0/kaku-x86_64-unknown-linux-musl.tar.gz"
      sha256 "ff0937e38655ed83c8fc78385b944ccbd17a1fdd1097af14b21001307f86ce0c"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "kaku"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kaku --version")

    (testpath/"t.kaku").write <<~KAKU
      board Test 40x20 #FFFFFF
        rect Box 10,5 20x10 #E4572E r=3
    KAKU
    assert_match "no issues found", shell_output("#{bin}/kaku lint t.kaku")
    system bin/"kaku", "t.kaku", "-e", "t.png"
    assert_path_exists testpath/"t.png"
  end
end
