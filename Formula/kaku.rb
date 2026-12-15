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
      url "https://github.com/loalf/kaku/releases/download/v0.4.1/kaku-aarch64-apple-darwin.tar.gz"
      sha256 "0ce26321d8169193f50dcb40e802aa22698c77193215cfe066b5123aca2bbd42"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.4.1/kaku-x86_64-apple-darwin.tar.gz"
      sha256 "43a857f35428250734a68007960281d93efd497624ed164968ec4161e24d5efd"
    end
  end

  # Static (musl) binaries, which run on any distribution.
  on_linux do
    on_arm do
      url "https://github.com/loalf/kaku/releases/download/v0.4.1/kaku-aarch64-unknown-linux-musl.tar.gz"
      sha256 "8cd08aab770ffaad6c9290b738091f0eb8776713584affb57c8d549d9d3b8e0e"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.4.1/kaku-x86_64-unknown-linux-musl.tar.gz"
      sha256 "315253767ec98540b12758bf7b149b6a32fd6d9b7bc0c1289226476d3ab88cd2"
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
