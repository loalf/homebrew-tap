class Kaku < Formula
  desc "Render Penpot files and write, check and render .kaku drawings"
  homepage "https://github.com/loalf/kaku"
  url "https://github.com/loalf/kaku/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "472f0bce4d382873bb06802168b9badd97f7f909f8a9d075bd17e2a9f7ea6cb1"
  license "MIT"
  head "https://github.com/loalf/kaku.git", branch: "master"

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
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
