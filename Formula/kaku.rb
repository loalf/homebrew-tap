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
      url "https://github.com/loalf/kaku/releases/download/v0.1.11/kaku-aarch64-apple-darwin.tar.gz"
      sha256 "36ca52cb3993d110fbb370994e44fe8dcd2749d1d375f9a3445c2cebdca03d33"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.1.11/kaku-x86_64-apple-darwin.tar.gz"
      sha256 "78897ccce9200914ce9488320152f657ecf6d040485675adcb4ac41e24f42e64"
    end
  end

  # Static (musl) binaries, which run on any distribution.
  on_linux do
    on_arm do
      url "https://github.com/loalf/kaku/releases/download/v0.1.11/kaku-aarch64-unknown-linux-musl.tar.gz"
      sha256 "62a063406019e8484e6ccee6faf2c1b55185c148440ab2a3700d5ce0382200fc"
    end
    on_intel do
      url "https://github.com/loalf/kaku/releases/download/v0.1.11/kaku-x86_64-unknown-linux-musl.tar.gz"
      sha256 "31fdb4da1620e70f2f116344eacf52728df611b1dd7d5ea1f3c87e5b3ebcb01e"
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
