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
      url "https://github.com/loalf/kaku/releases/download/v0.2.0/kaku-aarch64-apple-darwin.tar.gz"
      sha256 "4d3549122e737a182f90edaedfe8ce925d23d8d6a32782de48e4aa7cd58a309b"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.2.0/kaku-x86_64-apple-darwin.tar.gz"
      sha256 "c103cc2c4ef656ee4c20044ec3f4a432ddbb0210dced68424cca3d67905763c2"
    end
  end

  # Static (musl) binaries, which run on any distribution.
  on_linux do
    on_arm do
      url "https://github.com/loalf/kaku/releases/download/v0.2.0/kaku-aarch64-unknown-linux-musl.tar.gz"
      sha256 "1eee6cd36b9ce8fa0bda071ecb92b907ff6b646b508aecd1e9dd597e553676f3"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.2.0/kaku-x86_64-unknown-linux-musl.tar.gz"
      sha256 "8c3d576c4d6443bef7ae781799deb5b87e25a7c43702c2471907c036cb48f161"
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
