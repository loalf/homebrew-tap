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
      url "https://github.com/loalf/kaku/releases/download/v0.1.15/kaku-aarch64-apple-darwin.tar.gz"
      sha256 "85f8e09f8c78b207db1360675b864340446feb5fbbe1c1f0c730db90ba14ab70"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.1.15/kaku-x86_64-apple-darwin.tar.gz"
      sha256 "7e1a89b2a8d87b71ce804a52980d3e7223432e79b037d39f48e81549592bedfc"
    end
  end

  # Static (musl) binaries, which run on any distribution.
  on_linux do
    on_arm do
      url "https://github.com/loalf/kaku/releases/download/v0.1.15/kaku-aarch64-unknown-linux-musl.tar.gz"
      sha256 "43bc7b4e44552732407f19455060cf62eca00e0605ba98de7e84f88e536f777a"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.1.15/kaku-x86_64-unknown-linux-musl.tar.gz"
      sha256 "52212881aa2b397b9c62f9f565832a33c95694dcb7ea0719db48f454c6f5052e"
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
