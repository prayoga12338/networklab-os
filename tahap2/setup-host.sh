#!/bin/bash
# Siapkan host build Buildroot (Ubuntu 22.04/24.04). Jalankan sebagai pengguna biasa.
# Pemakaian: bash setup-host.sh /jalur/buildroot-2026.02.tar.xz
set -eu
[ "$(id -u)" -ne 0 ] || { echo "Jangan jalankan sebagai root."; exit 1; }
TARBALL="${1:?isi dengan jalur buildroot-2026.02.tar.xz}"

sudo apt-get update
sudo apt-get install -y build-essential libncurses-dev bc bison flex libssl-dev libelf-dev \
  wget curl cpio unzip rsync file git python3 perl gawk diffutils patch bzip2 xz-utils \
  qemu-system-x86 which

echo "SHA256 arsip (cocokkan dengan buildroot.org):"
sha256sum "$TARBALL"
tar -xf "$TARBALL" -C "$HOME"
ls -d "$HOME"/buildroot-2026.02
df -h "$HOME" | tail -1
free -h | head -2
echo "Syarat: RAM >= 8 GB dan ruang kosong >= 50 GB."
