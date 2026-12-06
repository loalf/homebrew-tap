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
      url "https://github.com/loalf/kaku/releases/download/v0.1.12/kaku-aarch64-apple-darwin.tar.gz"
      sha256 "0a4c6362684085e7abc10c9c199baf20766e99c0fcd3ab914a3014b213585527"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.1.12/kaku-x86_64-apple-darwin.tar.gz"
      sha256 "659b04bbdc6a6f014e501067338412b705434fd21d59e11854728d594b4bf0c1"
    end
  end

  # Static (musl) binaries, which run on any distribution.
  on_linux do
    on_arm do
      url "https://github.com/loalf/kaku/releases/download/v0.1.12/kaku-aarch64-unknown-linux-musl.tar.gz"
      sha256 "2789fa882a6461ea7d853fe2c8e65026de3ab192a026c1d7dc9f17fb01a8412e"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.1.12/kaku-x86_64-unknown-linux-musl.tar.gz"
      sha256 "f29d999bae2a261425dfb3ae71bb50347240667717a6c83093dae73dc4da9195"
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
