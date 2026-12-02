#!/usr/bin/env bash
# Menyiapkan alat proyek di Linux tanpa layar, misalnya sesi Claude Code di cloud:
# - Godot 4.7.2 resmi (dicek dengan SHA512 dari rilis godot-builds)
# - export template Windows dan Linux x86_64
# - Xvfb dan Mesa untuk screenshot otomatis
# - Python numpy, scipy, Pillow dan ffmpeg untuk skrip aset
# Aman dijalankan berulang kali: yang sudah terpasang dilewati.
#
# Pemakaian dari akar repo:  bash tools/pasang_alat_cloud.sh
# Di sesi cloud, repo godotengine/godot-builds harus bisa dibaca dulu (add_repo, hanya baca).
# Di Windows skrip ini tidak dipakai: pasang Godot 4.7.2 dari situs resminya.
set -euo pipefail

VERSI="4.7.2"
RILIS="https://github.com/godotengine/godot-builds/releases/download/${VERSI}-stable"
GODOT_DIR="${GODOT_DIR:-/opt/godot}"
TEMPLATE_DIR="${TEMPLATE_DIR:-$HOME/.local/share/godot/export_templates/${VERSI}.stable}"
LINK_BIN="${LINK_BIN-/usr/local/bin/godot}"
SEMENTARA="$(mktemp -d)"
trap 'rm -rf "$SEMENTARA"' EXIT

unduh_dan_cek() {  # unduh_dan_cek <nama file di rilis> <nama lokal>
  [ -f "$SEMENTARA/SHA512-SUMS.txt" ] || curl -fsSL --retry 3 -o "$SEMENTARA/SHA512-SUMS.txt" "$RILIS/SHA512-SUMS.txt"
  curl -fsSL --retry 3 -o "$SEMENTARA/$2" "$RILIS/$1"
  local hash
  hash="$(grep " $1\$" "$SEMENTARA/SHA512-SUMS.txt" | cut -d' ' -f1)"
  echo "$hash  $SEMENTARA/$2" | sha512sum -c --quiet -
}

if command -v apt-get >/dev/null && ! command -v xvfb-run >/dev/null; then
  apt-get update -qq
  apt-get install -y -qq xvfb xauth libgl1 libgl1-mesa-dri libglx-mesa0 libegl1 libxcursor1 libxinerama1 \
    libxrandr2 libxi6 libxkbcommon0 libxkbcommon-x11-0 libfontconfig1 ffmpeg >/dev/null
fi

python3 -c "import numpy, scipy, PIL" 2>/dev/null || pip install -q numpy scipy pillow

if [ ! -x "$GODOT_DIR/godot" ] || ! "$GODOT_DIR/godot" --version 2>/dev/null | grep -q "^${VERSI}.stable"; then
  echo "Mengunduh Godot ${VERSI}..."
  unduh_dan_cek "Godot_v${VERSI}-stable_linux.x86_64.zip" godot.zip
  mkdir -p "$GODOT_DIR"
  unzip -o -q "$SEMENTARA/godot.zip" -d "$SEMENTARA/godot"
  mv "$SEMENTARA/godot/Godot_v${VERSI}-stable_linux.x86_64" "$GODOT_DIR/godot"
  chmod +x "$GODOT_DIR/godot"
fi
if [ -n "$LINK_BIN" ]; then
  ln -sf "$GODOT_DIR/godot" "$LINK_BIN"
fi

if [ ! -f "$TEMPLATE_DIR/windows_release_x86_64.exe" ]; then
  echo "Mengunduh export template ${VERSI} (sekitar 1,2 GB)..."
  unduh_dan_cek "Godot_v${VERSI}-stable_export_templates.tpz" templates.tpz
  mkdir -p "$TEMPLATE_DIR"
  unzip -o -q "$SEMENTARA/templates.tpz" 'templates/windows_*x86_64*' 'templates/linux_*x86_64' \
    'templates/version.txt' -d "$SEMENTARA/tpl"
  cp "$SEMENTARA/tpl/templates/"* "$TEMPLATE_DIR/"
fi

echo "Alat siap: Godot $("$GODOT_DIR/godot" --version), template di $TEMPLATE_DIR"
