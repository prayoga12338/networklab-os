#!/bin/bash
# Build sistem Buildroot NetworkLab-os. Jalankan sebagai pengguna biasa (bukan root).
set -eu
BR_DIR="${BR_DIR:-$HOME/buildroot-2026.02}"
OUT="${OUT:-$HOME/br-out-networklab}"
EXT="$(cd "$(dirname "$0")" && pwd)"
[ "$(id -u)" -ne 0 ] || { echo "Jangan jalankan Buildroot sebagai root."; exit 1; }

make -C "$BR_DIR" O="$OUT" BR2_EXTERNAL="$EXT" networklab_router_defconfig
make -C "$OUT" -j"$(nproc)" 2>&1 | tee "$OUT/build.log"
echo "Selesai. Jalankan: bash $EXT/run.sh $OUT"
ls -lh "$OUT/images"
