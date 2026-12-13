#!/usr/bin/env bash
# Build script for MangoWC Arch ISO
# Usage: sudo ./build.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# /var/tmp itu disk (465G), bukan tmpfs/RAM.
# Jangan pakai /tmp — build 3.8G bikin /tmp penuh & clipboard (wl-copy) gagal.
WORK_DIR="/var/tmp/archiso-build"
# Saat dijalankan via sudo, $HOME berubah jadi /root. Pakai home user asal
# (dari sudo) supaya output tetap di ~/out dan gampang ditemukan/diupload.
if [[ -n "${SUDO_USER:-}" && "$SUDO_USER" != "root" ]]; then
    OUT_DIR="/home/$SUDO_USER/out/archiso-mango"
else
    OUT_DIR="$HOME/out/archiso-mango"
fi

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

# Kemarin output ketimbun di /root/out karena $HOME berubah saat sudo.
# Sekarang OUT_DIR sudah diarahkan ke home user asal; kembalikan juga
# kepemilikannya supaya file ISO bisa langsung dibaca/diupload user.
if [[ -n "${SUDO_USER:-}" && "$SUDO_USER" != "root" ]]; then
    chown -R "$SUDO_USER:$SUDO_USER" "$OUT_DIR"
fi

echo "=== Build complete ==="
ls -lh "$OUT_DIR"/*.iso 2>/dev/null || echo "No ISO found in $OUT_DIR"