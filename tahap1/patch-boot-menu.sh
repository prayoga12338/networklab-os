#!/bin/bash
# Ganti teks menu boot ISO dan atur pengguna/hostname sesi live.
# Dijalankan di HOST (bukan di chroot), saat Cubic berada di halaman
# "Generate" (atau sebelum menekan Generate), sebelum ISO dibuat.
# Pemakaian: bash patch-boot-menu.sh ~/cubic-networklab/custom-disk
set -eu
D="${1:?isi dengan folder custom-disk, mis. ~/cubic-networklab/custom-disk}"
[ -d "$D/boot/grub" ] || { echo "Folder $D/boot/grub tidak ditemukan"; exit 1; }

FILES=$(ls "$D"/boot/grub/grub.cfg "$D"/boot/grub/loopback.cfg "$D"/isolinux/*.cfg 2>/dev/null || true)
echo "Berkas yang akan diperiksa:"; echo "$FILES"
echo; echo "--- Baris yang mengandung 'Xubuntu' / 'Ubuntu' sebelum diubah ---"
grep -n -i -E "xubuntu|ubuntu" $FILES || true

for f in $FILES; do
  chmod u+w "$f" 2>/dev/null || true
  cp -n "$f" "$f.orig"
  sed -i -e 's/Try or Install Xubuntu/Try or Install NetworkLab-os/g' \
         -e 's/Xubuntu (safe graphics)/NetworkLab-os (safe graphics)/g' \
         -e 's/Install Xubuntu/Install NetworkLab-os/g' \
         -e 's/Try Xubuntu/Try NetworkLab-os/g' \
         -e 's/Xubuntu/NetworkLab-os/g' "$f"
  # pengguna dan hostname sesi live (parameter casper); hanya ditambah sekali
  if ! grep -q 'username=networklab' "$f"; then
    sed -i -E '/^\s*(linux|append)\s.*(casper|boot=casper)/ s#(---|$)#username=networklab hostname=networklab \1#' "$f"
  fi
done
echo; echo "--- Setelah diubah ---"
grep -n -E "NetworkLab|username=networklab" $FILES || true
echo; echo "Selesai. Cadangan asli tersimpan sebagai *.orig. Lanjutkan Generate di Cubic."
