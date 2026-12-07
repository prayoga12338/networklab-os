#!/bin/bash
# Verifikasi isi ISO terhadap folder custom-disk Cubic.
# Pemakaian: bash verify-iso.sh ISO.iso ~/cubic-networklab/custom-disk [--fix]
# Mengapa: Cubic pernah mengemas ISO sebelum mksquashfs selesai sehingga
# berkas squashfs di dalam ISO terpotong dan boot gagal di initramfs.
set -u
ISO="${1:?isi dengan nama berkas ISO}"
DISK="${2:?isi dengan folder custom-disk}"
FIX="${3:-}"
pgrep -a mksquashfs >/dev/null && { echo "mksquashfs MASIH berjalan. Tunggu sampai selesai."; exit 2; }
M=$(mktemp -d)
sudo mount -o loop,ro "$ISO" "$M" || exit 1
bad=()
for f in "$DISK"/casper/*.squashfs; do
  [ -f "$f" ] || continue
  n=$(basename "$f")
  a=$(stat -c %s "$f"); b=$(stat -c %s "$M/casper/$n" 2>/dev/null || echo 0)
  if [ "$a" = "$b" ]; then echo "OK    $n  $a"; else echo "BEDA  $n  disk=$a iso=$b"; bad+=("$n"); fi
done
sudo umount "$M"; rmdir "$M"
if [ ${#bad[@]} -eq 0 ]; then echo "ISO LENGKAP."; exit 0; fi
echo "ISO TIDAK LENGKAP: ${bad[*]}"
if [ "$FIX" = "--fix" ]; then
  OUT="${ISO%.iso}-fixed.iso"
  args=(-indev "$ISO" -outdev "$OUT" -boot_image any replay -overwrite on)
  for n in "${bad[@]}"; do args+=(-map "$DISK/casper/$n" "/casper/$n"); done
  args+=(-commit)
  xorriso "${args[@]}" && echo "ISO perbaikan: $OUT (jalankan verify-iso.sh lagi untuk memastikan)"
else
  echo "Tambahkan --fix untuk membuat ISO baru dengan berkas yang diganti."
  exit 1
fi
