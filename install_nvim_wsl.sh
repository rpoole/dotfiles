#!/usr/bin/env bash
# Install or upgrade Neovim and the Tree-sitter CLI on WSL.
set -euo pipefail

case "$(uname -m)" in
    x86_64) arch=x86_64; ts_arch=x64 ;;
    aarch64|arm64) arch=arm64; ts_arch=arm64 ;;
    *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
url="https://github.com/neovim/neovim/releases/latest/download/nvim-linux-$arch.appimage"
ts_url="https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-$ts_arch.gz"

echo "Downloading the latest stable Neovim..."
curl -fL --retry 3 -o "$tmpdir/nvim" "$url"
chmod u+x "$tmpdir/nvim"

# Check the download before replacing the current binary, even on WSL without FUSE.
version=$("$tmpdir/nvim" --appimage-extract-and-run --version)
[[ "$version" == "NVIM v"* ]] || { echo "Unexpected Neovim version output" >&2; exit 1; }

echo "Downloading the latest stable Tree-sitter CLI..."
curl -fL --retry 3 "$ts_url" | gzip -dc > "$tmpdir/tree-sitter"
chmod u+x "$tmpdir/tree-sitter"
ts_version=$("$tmpdir/tree-sitter" --version)
[[ "$ts_version" == "tree-sitter "* ]] || { echo "Unexpected Tree-sitter version output" >&2; exit 1; }

sudo install -m 755 "$tmpdir/nvim" "$tmpdir/tree-sitter" /usr/local/bin/
echo "Installed ${version%%$'\n'*} at /usr/local/bin/nvim"
echo "Installed $ts_version at /usr/local/bin/tree-sitter"
