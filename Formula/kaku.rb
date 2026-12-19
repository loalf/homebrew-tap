# The Homebrew formula for kaku. Each release fills in its version and the
# checksums of its binaries, and writes it to loalf/homebrew-tap as
# Formula/kaku.rb (see .github/workflows/release.yml in loalf/kaku): edit it
# there, in loalf/kaku.
#
# It installs the release's binary, built for each platform, so installing
# doesn't compile anything; `--HEAD` builds master with Rust.
class Kaku < Formula
  desc "Write, check and render .kaku drawings"
  homepage "https://github.com/loalf/kaku"
  license "MIT"

  head do
    url "https://github.com/loalf/kaku.git", branch: "master"
    depends_on "rust" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/loalf/kaku/releases/download/v0.5.1/kaku-aarch64-apple-darwin.tar.gz"
      sha256 "e6742966425d0f14b95fc9250fa10503b63e056a12dfe1165e668f1e3b3d54bf"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.5.1/kaku-x86_64-apple-darwin.tar.gz"
      sha256 "114c048ec41c6e33a0f0e0c04d5edaeea5189f5723e1f419b279a2770983d136"
    end
  end

  # Static (musl) binaries, which run on any distribution.
  on_linux do
    on_arm do
      url "https://github.com/loalf/kaku/releases/download/v0.5.1/kaku-aarch64-unknown-linux-musl.tar.gz"
      sha256 "1c0922edcbf820194199c6da366b0a59836fbcb95584667c5bbfea5ddc08bfb1"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.5.1/kaku-x86_64-unknown-linux-musl.tar.gz"
      sha256 "23d5ed3165b00b0de2af188df96c700705b4f1ee38ea086b51817f9a84aec0e2"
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
