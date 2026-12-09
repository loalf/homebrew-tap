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
      url "https://github.com/loalf/kaku/releases/download/v0.3.0/kaku-aarch64-apple-darwin.tar.gz"
      sha256 "301c11d743d8b191a63b0939833c9ea0212ad5f2e5f0e7666e1b7afeb3100307"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.3.0/kaku-x86_64-apple-darwin.tar.gz"
      sha256 "a24f3bae3f0a0bc23587f622bb3a3220edb880ce22ecbaf6c2c02c447ef99530"
    end
  end

  # Static (musl) binaries, which run on any distribution.
  on_linux do
    on_arm do
      url "https://github.com/loalf/kaku/releases/download/v0.3.0/kaku-aarch64-unknown-linux-musl.tar.gz"
      sha256 "89c1b2769c35c011e43eb3441ba65f1d7fa3864d54c57cabc38fbc7308c4f15a"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.3.0/kaku-x86_64-unknown-linux-musl.tar.gz"
      sha256 "c2989d4da0008fe811952f34f0e00cd1439e75cb6f56ed9f44b86eb9969eb578"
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
