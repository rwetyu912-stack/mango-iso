#!/usr/bin/env bash
# Build script for MangoWC Arch ISO
# Usage: sudo ./build.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# /var/tmp itu disk (465G), bukan tmpfs/RAM.
# Jangan pakai /tmp — build 3.8G bikin /tmp penuh & clipboard (wl-copy) gagal.
WORK_DIR="/var/tmp/archiso-build"
OUT_DIR="$HOME/out/archiso-mango"

echo "=== Building MangoWC Arch ISO ==="
echo "Source: $SCRIPT_DIR"
echo "Work:   $WORK_DIR"
echo "Output: $OUT_DIR"

# Check root
if [[ $EUID -ne 0 ]]; then
    echo "ERROR: Run as root (sudo ./build.sh)"
    exit 1
fi

# Check archiso installed
command -v mkarchiso >/dev/null 2>&1 || {
    echo "ERROR: archiso not installed. Install: pacman -S archiso"
    exit 1
}

# Clean previous build
rm -rf "$WORK_DIR"
mkdir -p "$OUT_DIR"

# Build ISO
cd "$SCRIPT_DIR"
mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" .

# Bersihkan work dir setelah build supaya nggak numpuk
rm -rf "$WORK_DIR"
rm -f /tmp/wl-copy-buffer-* 2>/dev/null || true

echo "=== Build complete ==="
ls -lh "$OUT_DIR"/*.iso 2>/dev/null || echo "No ISO found in $OUT_DIR"