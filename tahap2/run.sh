#!/bin/bash
# Jalankan sistem NetworkLab-os (Buildroot) di QEMU dengan satu perintah.
# Pemakaian: bash run.sh [folder-output]   (bawaan: ~/br-out-networklab)
# Keluar dari QEMU: Ctrl+A lalu X. SSH dari host: ssh -p 2222 netlab@localhost
set -eu
OUT="${1:-$HOME/br-out-networklab}"
KVM=""
[ -w /dev/kvm ] && KVM="-enable-kvm"
exec qemu-system-x86_64 -M pc $KVM -m 512 -smp 2 \
  -kernel "$OUT/images/bzImage" \
  -drive file="$OUT/images/rootfs.ext2",if=virtio,format=raw \
  -append "rootwait root=/dev/vda console=ttyS0" \
  -nographic \
  -netdev user,id=n0,hostfwd=tcp::2222-:22 \
  -device virtio-net-pci,netdev=n0
