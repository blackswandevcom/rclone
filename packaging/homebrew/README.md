# Homebrew packaging

Source of truth for the two Homebrew packages. Homebrew reads them from the tap repository [`amirhp-com/homebrew-tap`](https://github.com/amirhp-com/homebrew-tap), not from here. The old taps `blackswandevcom/homebrew-gui` and `homebrew-cli` only redirect there.

| File | Tap path | Installs |
|---|---|---|
| `Casks/rclone.rb` | `homebrew-tap/Casks/rclone.rb` | The macOS app, and links the `bsrclone` CLI from inside the bundle. Apple Silicon, macOS 14+. |
| `Formula/bsrclone.rb` | `homebrew-tap/Formula/bsrclone.rb` | The `bsrclone` CLI and `bsrcloned` daemon only, for macOS and Linux. |

```sh
brew install --cask amirhp-com/tap/rclone   # the Mac app (includes the CLI)
brew install amirhp-com/tap/bsrclone        # CLI and daemon only
```

Both provide a `bsrclone` command, so install one or the other.

## Updating after a release

```sh
V=$(cat VERSION)
gh release download "v$V" -R blackswandevcom/rclone -p "BlackSwanDev-rClone.dmg" -p "checksums.txt" -D /tmp/pd-release
shasum -a 256 /tmp/pd-release/BlackSwanDev-rClone.dmg   # -> sha256 in Casks/rclone.rb
cat /tmp/pd-release/checksums.txt                     # -> the four sha256 values in Formula/bsrclone.rb
```

Set `version` and the checksums in both files, copy them into the tap, run `brew audit --strict amirhp-com/tap/rclone` and `brew audit --strict amirhp-com/tap/bsrclone`, and push the tap.
