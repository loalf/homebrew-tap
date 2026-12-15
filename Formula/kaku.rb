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
      url "https://github.com/loalf/kaku/releases/download/v0.5.0/kaku-aarch64-apple-darwin.tar.gz"
      sha256 "6502dfa1d5b301b1bb6b04156ffbc860ce37dc5e16600112e69a5f10ca1b7394"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.5.0/kaku-x86_64-apple-darwin.tar.gz"
      sha256 "fc64b1d0eba1d1d7a725807c3b7b1dd4b4364acd9e7cadef40a509052d9c6467"
    end
  end

  # Static (musl) binaries, which run on any distribution.
  on_linux do
    on_arm do
      url "https://github.com/loalf/kaku/releases/download/v0.5.0/kaku-aarch64-unknown-linux-musl.tar.gz"
      sha256 "d0a9ea2319c24431f9482cf9748b67e6aeb0e785ca8401f9b0b50f5e4465a081"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.5.0/kaku-x86_64-unknown-linux-musl.tar.gz"
      sha256 "b8577f2a7802b91133d13983fc1596dcdf56f9e28ae8032e0d1e889c24103912"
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
