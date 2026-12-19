#!/usr/bin/env bash
# Install or upgrade Neovim from the latest stable Linux AppImage.
set -euo pipefail

case "$(uname -m)" in
    x86_64) arch=x86_64 ;;
    aarch64|arm64) arch=arm64 ;;
    *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
url="https://github.com/neovim/neovim/releases/latest/download/nvim-linux-$arch.appimage"

echo "Downloading the latest stable Neovim..."
curl -fL --retry 3 -o "$tmpdir/nvim" "$url"
chmod u+x "$tmpdir/nvim"

# Check the download before replacing the current binary, even on WSL without FUSE.
version=$("$tmpdir/nvim" --appimage-extract-and-run --version)
[[ "$version" == "NVIM v"* ]] || { echo "Unexpected Neovim version output" >&2; exit 1; }

sudo install -m 755 "$tmpdir/nvim" /usr/local/bin/nvim
echo "Installed ${version%%$'\n'*} at /usr/local/bin/nvim"
