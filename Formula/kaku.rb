class Kaku < Formula
  desc "Render Penpot files and write, check and render .kaku drawings"
  homepage "https://github.com/loalf/kaku"
  url "https://github.com/loalf/kaku/archive/refs/tags/v0.1.3.tar.gz"
  sha256 "dcf8c69361b4bcfe027f8cca52ce8c40e362799f069271da045502f0793bb6fa"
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
