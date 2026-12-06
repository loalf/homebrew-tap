# loalf/tap

Homebrew formulae by loalf.

```sh
brew install loalf/tap/kaku
brew install loalf/tap/kaku-viewer
```

| Formula | What it is |
|---|---|
| [kaku](https://github.com/loalf/kaku) | Render Penpot files and write, check and render `.kaku` drawings |
| [kaku-viewer](https://github.com/loalf/kaku-viewer) | View Kaku drawings |

## Releasing a new kaku version

1. In the kaku repo, bump `version` in `Cargo.toml`, commit, then tag and
   push: `git tag -a vX.Y.Z -m "kaku X.Y.Z" && git push origin master vX.Y.Z`.
2. Here, update `url` and `sha256` in `Formula/kaku.rb`. The checksum is
   `curl -fsSL https://github.com/loalf/kaku/archive/refs/tags/vX.Y.Z.tar.gz | shasum -a 256`.
3. Commit and push. Users get it with `brew upgrade kaku`.
