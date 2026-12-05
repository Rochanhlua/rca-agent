#!/bin/sh
set -eu

REPO="Rochanhlua/rca-agent"
BIN="rca-agent"

os="$(uname -s)"
arch="$(uname -m)"

case "$os" in
  Linux)
    if [ -n "${PREFIX:-}" ] && [ -d "$PREFIX/bin" ] && echo "$PREFIX" | grep -q "com.termux"; then
      target="aarch64-linux-android"
      dest="$PREFIX/bin"
    else
      case "$arch" in
        x86_64|amd64) target="x86_64-unknown-linux-musl" ;;
        *) echo "Unsupported Linux architecture: $arch" >&2; exit 1 ;;
      esac
      dest="$HOME/.local/bin"
    fi
    ;;
  Darwin)
    case "$arch" in
      arm64) target="aarch64-apple-darwin" ;;
      x86_64) target="x86_64-apple-darwin" ;;
      *) echo "Unsupported macOS architecture: $arch" >&2; exit 1 ;;
    esac
    dest="$HOME/.local/bin"
    ;;
  *)
    echo "Unsupported OS: $os" >&2
    exit 1
    ;;
esac

tag="$(curl -fsSL -o /dev/null -w '%{url_effective}' "https://github.com/$REPO/releases/latest" | sed 's|.*/||')"
[ -n "$tag" ] || { echo "Could not determine the latest release" >&2; exit 1; }

base="https://github.com/$REPO/releases/download/$tag"
name="$BIN-$tag-$target"
asset="$name.tar.gz"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Downloading $asset ..."
curl -fsSL "$base/$asset" -o "$tmp/$asset"
curl -fsSL "$base/SHA256SUMS.txt" -o "$tmp/SHA256SUMS.txt"

expected="$(grep " $asset\$" "$tmp/SHA256SUMS.txt" | awk '{print $1}')"
[ -n "$expected" ] || { echo "No checksum found for $asset" >&2; exit 1; }

if command -v sha256sum >/dev/null 2>&1; then
  actual="$(sha256sum "$tmp/$asset" | awk '{print $1}')"
else
  actual="$(shasum -a 256 "$tmp/$asset" | awk '{print $1}')"
fi
[ "$expected" = "$actual" ] || { echo "Checksum mismatch" >&2; exit 1; }

tar xzf "$tmp/$asset" -C "$tmp"
[ -f "$tmp/$name/$BIN" ] || { echo "Binary not found in archive" >&2; exit 1; }

mkdir -p "$dest"
install -m 755 "$tmp/$name/$BIN" "$dest/$BIN"
echo "Installed $BIN $tag to $dest/$BIN"

case ":$PATH:" in
  *":$dest:"*) ;;
  *) echo "Add $dest to your PATH." ;;
esac
