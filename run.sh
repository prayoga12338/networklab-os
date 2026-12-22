
#!/bin/sh

# Pakai: ./run.sh [path/ke/disk.img]

IMG="${1:-$HOME/buildroot-2026.02/output/images/disk.img}"

[ -f "$IMG" ] || { echo "Image tidak ditemukan: $IMG"; exit 1; }

exec qemu-system-x86_64 -m 512 \
  -drive file="$IMG",format=raw \
  -nic user,model=e1000 \
  -display curses

