#!/bin/bash
# NetworkLab-os: skrip yang berjalan sekali saat pertama kali login.
MARK="$HOME/.config/networklab/.firstlogin-done"
[ -f "$MARK" ] && exit 0
mkdir -p "$HOME/.config/networklab" "$HOME/NetworkLab-Labs"
cat > "$HOME/NetworkLab-Labs/PANDUAN.txt" <<'TXT'
Selamat datang di NetworkLab-os  (Learn . Experiment . Connect)

Alat yang tersedia:
  wireshark / tshark   analisis paket
  nmap                 pemindaian jaringan
  tcpdump, mtr, traceroute, iperf3, dig, ss, ip

Latihan awal:
  1. ip -br addr                      lihat alamat IP
  2. nmap -sn 10.0.2.0/24             temukan host (jaringan NAT VirtualBox)
  3. sudo tcpdump -i any -c 20        tangkap 20 paket
  4. wireshark                        buka analisis grafis

Gunakan hanya pada jaringan milik sendiri atau dengan izin.
TXT
if command -v zenity >/dev/null; then
  zenity --info --width=420 --title="NetworkLab-os" \
    --text="Selamat datang di NetworkLab-os!\n\nPanduan latihan ada di folder ~/NetworkLab-Labs/PANDUAN.txt" 2>/dev/null &
fi
touch "$MARK"
