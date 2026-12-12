# NetworkLab-os - Tahap 1 (Kelompok 1: Distro Lab Jaringan)

Distro kustom berbasis **Xubuntu 24.04.5 LTS (XFCE)** yang dibangun dengan **Cubic**.
Tagline: *Learn . Experiment . Connect*

## Status ringkas
| Versi | Status |
|---|---|
| **ISO 1.0** | Terbukti: boot live, instal, boot dari disk, nmap, Wireshark (tangkap paket), skrip first-login. Butuh langkah perbaikan manual (lihat di bawah). |
| **ISO 1.1** | Boot live dan seeding snap berhasil, tetapi penginstal menampilkan "Ada yang salah" begitu jendelanya terbuka. Penyebab belum ditemukan. Lihat bagian "Catatan ISO 1.1". |

## Isi repositori
```
tahap1/
  customize.sh              kustomisasi (dijalankan di chroot Cubic)
  packages-install.txt      20 paket + alasan pemilihan
  packages-remove.txt       paket yang dihapus
  overlay-firstlogin.sh     skrip first-login
  apply-branding.sh         branding pasca-instal (layar loading, nama menu GRUB)
  plymouth/networklab-os/   tema layar loading
  systemd/                  layanan penambah grup wireshark (v1.1)
  patch-boot-menu.sh        ganti teks menu boot ISO (di host)
  verify-iso.sh             cek isi ISO vs custom-disk, opsi --fix (di host)
  assets/                   logo dan wallpaper
tahap2/                     diisi pada Tahap 2
```
Versi 1.0 dari `customize.sh` ada pada riwayat Git (commit `bd97ae7`). Berkas `customize.sh`
saat ini adalah versi 1.1.

## Langkah build ISO 1.0 dari nol
Host: Ubuntu 22.04/24.04, RAM >= 8 GB, disk kosong >= 50 GB.

1. Pasang alat: `sudo apt-add-repository universe && sudo apt-add-repository ppa:cubic-wizard/release && sudo apt update && sudo apt install -y cubic git`
2. Unduh **xubuntu-24.04.5-desktop-amd64.iso** ke folder kosong `~/cubic-networklab` dan cocokkan SHA256-nya dengan `SHA256SUMS` di mirror.
3. Ambil kit versi 1.0: `git clone https://github.com/prayoga12338/networklab-os.git ~/networklab-os-kit && cd ~/networklab-os-kit && git checkout 7f2d03a`
4. `cubic ~/cubic-networklab`, pilih ISO, biarkan isian Custom Disk bawaan. Pada halaman
   penghapusan snap, build 1.0 mencentang **Thunderbird**.
5. Di terminal chroot Cubic, salin folder kit lewat ikon Copy, lalu jalankan
   `bash /root/networklab-os-kit/tahap1/customize.sh` sampai muncul `SELESAI`.
6. Halaman Compression: **xz**, lalu Generate.
7. **Jangan menutup Cubic sebelum `pgrep -a mksquashfs` kosong.** Pada build 1.0 dan 1.1 Cubic
   mengemas ISO sebelum kompresi selesai sehingga satu berkas `squashfs` di dalam ISO terpotong
   dan boot berhenti di `initramfs`.
8. Periksa dan perbaiki ISO (di host):
   `bash tahap1/verify-iso.sh <iso> ~/cubic-networklab/custom-disk` dan, bila ada baris `BEDA`,
   ulangi dengan `--fix`. Hasilnya `<iso>-fixed.iso`.
9. (Opsional) Perbaiki `md5sum.txt` di dalam ISO agar pemeriksaan integritas penginstal lolos:
   ```
   mount -o loop,ro <iso> /mnt/iso ; cp /mnt/iso/md5sum.txt /tmp/ ; chmod u+w /tmp/md5sum.txt
   md5sum custom-disk/casper/minimal.standard.live.squashfs      # hash baru
   sed -i 's/<hash lama>/<hash baru>/' /tmp/md5sum.txt ; umount /mnt/iso
   xorriso -indev <iso> -outdev <iso-baru> -boot_image any replay -overwrite on \
           -map /tmp/md5sum.txt /md5sum.txt -commit
   ```
   Pada ISO 1.1, langkah ini mengubah hasil `md5check` di log penginstal dari `fail` menjadi `pass`.

## Instalasi dan perbaikan pasca-instal (ISO 1.0)
1. VirtualBox: Linux Ubuntu 64-bit, RAM 4 GB, CPU 2, disk 25 GB (di drive dengan ruang cukup),
   Display **VBoxSVGA** 128 MB tanpa 3D, jaringan NAT.
2. Boot ISO, pilih "Try or Install". Penginstal (snap `ubuntu-desktop-bootstrap`) hanya bisa
   dibuka jika seeding snap `seeded: true`. Pada ISO 1.0 entri Thunderbird masih ada di
   `seed.yaml` meski snap-nya dihapus, jadi buang dulu di sesi live:
   ```
   sudo cp /var/lib/snapd/seed/seed.yaml /var/lib/snapd/seed/seed.yaml.bak
   sudo python3 - <<'PY'
   import yaml
   p="/var/lib/snapd/seed/seed.yaml"; d=yaml.safe_load(open(p))
   d["snaps"]=[s for s in d["snaps"] if s.get("name")!="thunderbird"]
   yaml.safe_dump(d,open(p,"w"),default_flow_style=False)
   PY
   sudo systemctl restart snapd; sleep 30; snap debug seeding | head -3
   ```
3. Instal: Bahasa Indonesia, tanpa internet, instalasi interaktif, "Hapus disk dan pasang".
4. Setelah boot dari disk: `sudo usermod -aG wireshark $USER` (login ulang), lalu
   `bash tahap1/apply-branding.sh` dan reboot untuk layar loading NetworkLab-os.
   Layar loading sesi live tetap bawaan Xubuntu karena memakai `initrd` ISO asli.

## Hasil uji (ISO 1.0)
Boot live, instal sampai selesai, boot dari disk dengan wallpaper dan logo NetworkLab-os,
nmap 7.94, Wireshark menangkap paket pada enp0s3 sebagai pengguna biasa, dan `PANDUAN.txt`
dari skrip first-login terbukti di VirtualBox. Layar loading NetworkLab-os tampil setelah
`apply-branding.sh`.

## Catatan ISO 1.1
Perbaikan yang terbukti: `PRETTY_NAME` NetworkLab-os (kotak "Update the release description"
dimatikan), pengguna sesi live `networklab` (parameter `username=`), seeding snap `true`
tanpa perbaikan manual (snap tidak dihapus di Cubic), nama penginstal NetworkLab-os, dan
`md5check` lolos setelah `md5sum.txt` diperbaiki.
Masalah: penginstal menampilkan "Ada yang salah" sebelum pilihan apa pun. Sudah disingkirkan:
parameter `username=`, snap Thunderbird (dugaan, belum diuji tuntas), `install-sources.yaml`,
checksum, `/etc/default/grub`, `plymouthd.conf`, dan layanan grup wireshark. Log antarmuka
mencatat galat rendering `fl_view_set_textures`; penyebab sebenarnya belum diketahui.

## Memenuhi rubrik Tahap 1
| Ketentuan | Lokasi |
|---|---|
| ISO boot dan install | ISO 1.0 (lihat Hasil uji) |
| >= 10 paket + alasan | `packages-install.txt` (20 paket) |
| Hapus paket tak perlu | `packages-remove.txt` |
| XFCE, wallpaper, logo, nama | basis Xubuntu; `customize.sh`; `apply-branding.sh` |
| Bahasa, zona waktu, pengguna awal | `customize.sh`; `patch-boot-menu.sh` (sesi live) |
| Skrip first-login | `overlay-firstlogin.sh` |
| Reproducible | README ini, `verify-iso.sh`; langkah manual dicatat di atas |

## Log kontribusi
| Anggota | GitHub | Kontribusi |
|---|---|---|
| (isi) | (isi) | (isi) |
