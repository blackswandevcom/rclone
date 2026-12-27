# Homebrew packaging

Source of truth for the two Homebrew packages. Homebrew reads them from the tap repositories [`blackswandevcom/homebrew-gui`](https://github.com/blackswandevcom/homebrew-gui) (apps) and [`blackswandevcom/homebrew-cli`](https://github.com/blackswandevcom/homebrew-cli) (command-line tools), not from here.

| File | Tap path | Installs |
|---|---|---|
| `Casks/rclone.rb` | `homebrew-gui/Casks/rclone.rb` | The macOS app, and links the `pdrclone` CLI from inside the bundle. Apple Silicon, macOS 14+. |
| `Formula/pdrclone.rb` | `homebrew-cli/Formula/pdrclone.rb` | The `pdrclone` CLI and `pdrcloned` daemon only, for macOS and Linux. |

```sh
brew install --cask blackswandevcom/gui/rclone   # the Mac app (includes the CLI)
brew install blackswandevcom/cli/pdrclone        # CLI and daemon only
```

Both provide a `pdrclone` command, so install one or the other.

## Updating after a release

```sh
V=$(cat VERSION)
gh release download "v$V" -R blackswandevcom/rclone -p "BlackSwanDev-rClone.dmg" -p "checksums.txt" -D /tmp/pd-release
shasum -a 256 /tmp/pd-release/BlackSwanDev-rClone.dmg   # -> sha256 in Casks/rclone.rb
cat /tmp/pd-release/checksums.txt                     # -> the four sha256 values in Formula/pdrclone.rb
```

Set `version` and the checksums in both files, copy them into the taps, run `brew audit --strict blackswandevcom/gui/rclone` and `brew audit --strict blackswandevcom/cli/pdrclone`, and push both taps.
