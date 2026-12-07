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
      url "https://github.com/loalf/kaku/releases/download/v0.1.14/kaku-aarch64-apple-darwin.tar.gz"
      sha256 "e06c0efb9824b75b2ae8a65655ca598e10c9cd20688208fe9957382f7f6efc74"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.1.14/kaku-x86_64-apple-darwin.tar.gz"
      sha256 "0f746c4fb97b8ca65e35ccd2160c7e44993468cc5f281b62fd462f14209db5e6"
    end
  end

  # Static (musl) binaries, which run on any distribution.
  on_linux do
    on_arm do
      url "https://github.com/loalf/kaku/releases/download/v0.1.14/kaku-aarch64-unknown-linux-musl.tar.gz"
      sha256 "ccffd972c8be36222b8cf3e5e1a1c37b5f48f2b6bbf8672eb319fef8187ab00c"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.1.14/kaku-x86_64-unknown-linux-musl.tar.gz"
      sha256 "5df86b919123d2d908ffc16d0793adc88744b7b7f9c433a4b55060dadf5c63b4"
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
