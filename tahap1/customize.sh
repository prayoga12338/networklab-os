#!/bin/bash
# NetworkLab-os - skrip kustomisasi Tahap 1
# Dijalankan DI DALAM terminal chroot Cubic (sebagai root).
# Lokasi kit di chroot: /root/networklab-os-kit
set -u
KIT="$(cd "$(dirname "$0")" && pwd)"
export DEBIAN_FRONTEND=noninteractive
LOG=/root/networklab-customize.log
exec > >(tee -a "$LOG") 2>&1

echo "== [1/8] Repositori dan update =="
add-apt-repository -y universe >/dev/null 2>&1 || true
apt-get update

echo "== [2/8] Hapus paket tidak perlu =="
grep -v '^#' "$KIT/packages-remove.txt" | while read -r p; do
  [ -n "$p" ] && apt-get purge -y "$p" || true
done
apt-get autoremove -y --purge

echo "== [3/8] Pasang paket lab jaringan =="
echo "wireshark-common wireshark-common/install-setuid boolean true" | debconf-set-selections
grep -v '^#' "$KIT/packages-install.txt" | cut -d'|' -f1 | while read -r p; do
  [ -n "$p" ] && { apt-get install -y "$p" || echo "GAGAL: $p" >> /root/paket-gagal.txt; }
done
apt-get install -y zenity || true
# Izinkan semua pengguna baru menangkap paket tanpa sudo
if ! grep -q '^EXTRA_GROUPS=.*wireshark' /etc/adduser.conf; then
  sed -i 's/^#\?EXTRA_GROUPS=.*/EXTRA_GROUPS="dialout cdrom floppy audio video plugdev users wireshark"/' /etc/adduser.conf
  sed -i 's/^#\?ADD_EXTRA_GROUPS=.*/ADD_EXTRA_GROUPS=1/' /etc/adduser.conf
fi

echo "== [4/8] Branding: nama distro =="
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="NetworkLab-os (berbasis Ubuntu)"/' /etc/os-release
grep -q '^VARIANT=' /etc/os-release || echo 'VARIANT="NetworkLab-os"' >> /etc/os-release
sed -i 's/^DISTRIB_DESCRIPTION=.*/DISTRIB_DESCRIPTION="NetworkLab-os"/' /etc/lsb-release
echo "NetworkLab-os \\n \\l" > /etc/issue
echo "NetworkLab-os" > /etc/issue.net
echo "networklab" > /etc/hostname
sed -i 's/127.0.1.1.*/127.0.1.1\tnetworklab/' /etc/hosts

echo "== [5/8] Logo dan wallpaper =="
install -Dm644 "$KIT/assets/networklab-icon-256.png" /usr/share/icons/hicolor/256x256/apps/networklab-os.png
install -Dm644 "$KIT/assets/networklab-icon-64.png"  /usr/share/icons/hicolor/64x64/apps/networklab-os.png
install -Dm644 "$KIT/assets/networklab-icon-256.png" /usr/share/pixmaps/networklab-os.png
install -Dm644 "$KIT/assets/networklab-logo-full.png" /usr/share/pixmaps/networklab-os-logo.png
install -Dm644 "$KIT/assets/networklab-wallpaper.png" /usr/share/backgrounds/networklab-wallpaper.png
# Timpa wallpaper bawaan Xubuntu sebagai cadangan
for f in /usr/share/backgrounds/xubuntu-wallpaper.png /usr/share/backgrounds/xfce/xfce-shapes.svg; do
  [ -e "$f" ] && cp /usr/share/backgrounds/networklab-wallpaper.png "$f" 2>/dev/null || true
done
mkdir -p /etc/xdg/xfce4/xfconf/xfce-perchannel-xml
{
echo '<?xml version="1.0" encoding="UTF-8"?>'
echo '<channel name="xfce4-desktop" version="1.0"><property name="backdrop" type="empty"><property name="screen0" type="empty">'
for m in monitor0 monitorVirtual-1 monitorVirtual1 monitorVGA-1 monitorHDMI-1 monitorLVDS-1 monitoreDP-1; do
  echo "<property name=\"$m\" type=\"empty\"><property name=\"workspace0\" type=\"empty\">"
  echo '<property name="color-style" type="int" value="0"/><property name="image-style" type="int" value="5"/>'
  echo '<property name="last-image" type="string" value="/usr/share/backgrounds/networklab-wallpaper.png"/>'
  echo '</property></property>'
done
echo '</property></property></channel>'
} > /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml

echo "== [6/8] Bahasa, zona waktu, pengguna awal =="
apt-get install -y language-pack-id language-pack-gnome-id || true
cat > /etc/default/locale <<L
LANG=id_ID.UTF-8
LANGUAGE=id_ID:id
L
locale-gen id_ID.UTF-8 || true
echo "Asia/Makassar" > /etc/timezone
ln -sf /usr/share/zoneinfo/Asia/Makassar /etc/localtime
# Sesi live: pengguna awal networklab
cat > /etc/casper.conf <<C
export USERNAME="networklab"
export USERFULLNAME="NetworkLab User"
export HOST="networklab"
export BUILD_SYSTEM="Ubuntu"
export FLAVOUR="NetworkLab-os"
C

echo "== [7/8] Skrip first-login =="
install -Dm755 "$KIT/overlay-firstlogin.sh" /usr/local/bin/networklab-firstlogin.sh
install -d /etc/skel/.config/autostart
cat > /etc/skel/.config/autostart/networklab-firstlogin.desktop <<D
[Desktop Entry]
Type=Application
Name=NetworkLab-os First Login
Exec=/usr/local/bin/networklab-firstlogin.sh
Icon=networklab-os
X-GNOME-Autostart-enabled=true
D
# Pintasan desktop untuk alat utama
install -d /etc/skel/Desktop
for app in org.wireshark.Wireshark wireshark; do
  [ -f /usr/share/applications/$app.desktop ] && cp /usr/share/applications/$app.desktop /etc/skel/Desktop/ && break
done
chmod +x /etc/skel/Desktop/*.desktop 2>/dev/null || true

echo "== [8/8] Bersih-bersih =="
apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/* ~/.bash_history
echo "SELESAI. Cek /root/paket-gagal.txt bila ada paket gagal."
