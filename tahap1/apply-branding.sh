#!/bin/bash
# Terapkan branding NetworkLab-os pada sistem yang SUDAH TERINSTAL (pasca-instal).
# Mengganti layar loading (Plymouth), nama menu GRUB, dan nama distro.
# Pemakaian (di sistem terinstal, dari folder repositori):
#   bash tahap1/apply-branding.sh
set -eu
[ "$(id -u)" = 0 ] || exec sudo bash "$0" "$@"
KIT="$(cd "$(dirname "$0")" && pwd)"
T=/usr/share/plymouth/themes/networklab-os

[ -f "$KIT/plymouth/networklab-os/networklab-os.script" ] || { echo "Folder plymouth/ tidak ditemukan di $KIT"; exit 1; }
ls /usr/lib/*/plymouth/script.so >/dev/null 2>&1 || { echo "Modul plymouth script.so tidak ada, dibatalkan."; exit 1; }

install -d "$T"
cp "$KIT"/plymouth/networklab-os/* "$T"/
update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth \
  "$T/networklab-os.plymouth" 200
update-alternatives --set default.plymouth "$T/networklab-os.plymouth"
mkdir -p /etc/plymouth
printf '[Daemon]\nTheme=networklab-os\nShowDelay=0\n' > /etc/plymouth/plymouthd.conf
update-initramfs -u -k all

if grep -q '^GRUB_DISTRIBUTOR=' /etc/default/grub; then
  sed -i 's/^GRUB_DISTRIBUTOR=.*/GRUB_DISTRIBUTOR="NetworkLab-os"/' /etc/default/grub
else
  echo 'GRUB_DISTRIBUTOR="NetworkLab-os"' >> /etc/default/grub
fi
update-grub

sed -i --follow-symlinks 's/^PRETTY_NAME=.*/PRETTY_NAME="NetworkLab-os (berbasis Ubuntu)"/' /etc/os-release
echo "Selesai. Reboot untuk melihat layar loading baru."
echo "Cek tema di initramfs: lsinitramfs /boot/initrd.img-\$(uname -r) | grep -c networklab"
