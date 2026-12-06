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
      url "https://github.com/loalf/kaku/releases/download/v0.1.13/kaku-aarch64-apple-darwin.tar.gz"
      sha256 "5adad99065959edd8ec6d9f4c19bbf3f31a28ca91eca4007f5e572d558507a49"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.1.13/kaku-x86_64-apple-darwin.tar.gz"
      sha256 "22324c486e0f375a2bb3568787a4d40d55164e3707da2136f31f83c865bc6b34"
    end
  end

  # Static (musl) binaries, which run on any distribution.
  on_linux do
    on_arm do
      url "https://github.com/loalf/kaku/releases/download/v0.1.13/kaku-aarch64-unknown-linux-musl.tar.gz"
      sha256 "641cfba9aa5b81c1ad0306be8dce561c2a096a35ef87b8c19028bbb4c55de2f6"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.1.13/kaku-x86_64-unknown-linux-musl.tar.gz"
      sha256 "63d1fe7251339bbae638d2a099bf599a8a60546b2c0a7a4aabd47b40d1e5b978"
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
