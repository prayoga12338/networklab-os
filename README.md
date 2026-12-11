# NetworkLab-os - Tahap 1 (Kelompok 1: Distro Lab Jaringan)

Distro kustom berbasis **Xubuntu 24.04.5 LTS (XFCE)** yang dibangun dengan **Cubic**.
Tagline: *Learn . Experiment . Connect*

## Isi repositori
```
tahap1/
  customize.sh              kustomisasi (dijalankan di chroot Cubic)
  packages-install.txt      20 paket + alasan pemilihan
  packages-remove.txt       paket yang dihapus
  overlay-firstlogin.sh     skrip first-login
  plymouth/networklab-os/   tema layar boot (logo NetworkLab-os)
  systemd/                  layanan penambah grup wireshark
  patch-boot-menu.sh        ganti teks menu boot ISO (di host)
  verify-iso.sh             cek isi ISO vs custom-disk (di host)
  assets/                   logo dan wallpaper
tahap2/                     diisi pada Tahap 2
```

## Langkah build dari nol
Host: Ubuntu 22.04/24.04, RAM >= 8 GB, disk kosong >= 50 GB.

1. Pasang Cubic dan Git: `sudo apt-add-repository universe && sudo apt-add-repository ppa:cubic-wizard/release && sudo apt update && sudo apt install -y cubic git`
2. Unduh **xubuntu-24.04.5-desktop-amd64.iso** dari xubuntu.org ke folder kosong `~/cubic-networklab`, cocokkan SHA256-nya dengan `SHA256SUMS` di mirror.
3. `git clone https://github.com/prayoga12338/networklab-os.git ~/networklab-os-kit`
4. Jalankan `cubic ~/cubic-networklab`, pilih ISO, dan isi halaman proyek:
   - **Version** `1.1`, **Filename** `NetworkLab-os-1.1-amd64.iso`, **Volume ID** `NetworkLab-os 1.1`,
     **Release** `NetworkLab-os`, **Disk Name** `NetworkLab-os 1.1`
   - **Hilangkan centang "Update the release description"**. Jika dicentang, Cubic menimpa
     `PRETTY_NAME` menjadi Xubuntu.
5. Halaman "Select snap packages to remove": **jangan centang apa pun**. Menghapus snap
   (mis. Thunderbird) membuat `seed.yaml` masih menyebutnya, snap seeding gagal, dan
   penginstal (yang berupa snap) tidak bisa dijalankan.
6. Di terminal chroot Cubic, salin folder kit (ikon Copy), lalu:
   `bash /root/networklab-os-kit/tahap1/customize.sh` sampai muncul `SELESAI`.
   Periksa `/root/paket-gagal.txt` (tidak ada berkas berarti semua paket terpasang).
7. Halaman Kernel: biarkan bawaan. Sebelum menekan Generate, di terminal host:
   `bash ~/networklab-os-kit/tahap1/patch-boot-menu.sh ~/cubic-networklab/custom-disk`
8. Halaman Compression: pilih **gzip** atau **xz**, lalu Generate.
9. **Jangan menutup Cubic sebelum `pgrep -a mksquashfs` kosong.** Cubic bisa melaporkan sukses
   padahal kompresi masih berjalan.
10. Verifikasi: `bash ~/networklab-os-kit/tahap1/verify-iso.sh <iso> ~/cubic-networklab/custom-disk`
    Jika ada berkas `BEDA`, ulangi dengan `--fix`, lalu verifikasi ISO `-fixed.iso`.

## Uji di VirtualBox
VM: Linux Ubuntu 64-bit, RAM 4 GB, CPU 2, disk 25 GB (letakkan di drive dengan ruang cukup),
Display: **VBoxSVGA**, Video Memory 128 MB, 3D tidak dicentang, jaringan NAT.
Boot ISO -> sesi live -> Install (Bahasa Indonesia, instalasi interaktif, Hapus disk) ->
cabut ISO -> boot dari disk.

## Hasil uji (ISO 1.0, Desember 2026)
Boot live, instalasi, boot dari disk, nmap, Wireshark (tangkap paket pada enp0s3), dan
skrip first-login terbukti berjalan di VirtualBox. Masalah yang ditemukan dan perbaikannya
tercantum pada langkah 4-5, 7, 9-10 di atas.

## Memenuhi rubrik Tahap 1
| Ketentuan | Lokasi |
|---|---|
| >= 10 paket + alasan | `packages-install.txt` (20 paket) |
| Hapus paket tak perlu | `packages-remove.txt` |
| XFCE, wallpaper, logo, nama | basis Xubuntu; langkah 4-6 `customize.sh`; `plymouth/`; `patch-boot-menu.sh` |
| Bahasa, zona waktu, pengguna awal | langkah 7 `customize.sh`; `patch-boot-menu.sh` (parameter `username=`) |
| Skrip first-login | `overlay-firstlogin.sh` |
| Reproducible | README ini, `verify-iso.sh` |

## Catatan yang belum terverifikasi (v1.1)
Tema Plymouth, parameter `username=networklab` pada menu boot, layanan grup wireshark, dan
penandaan pintasan Wireshark sebagai tepercaya baru ditulis dan belum diuji di ISO.
Catat hasil ujinya di sini setelah build.

## Branding pasca-instal (ISO 1.0)
Layar loading pada sesi live memakai `initrd` bawaan ISO asli dan tetap bertuliskan Xubuntu.
Pada sistem yang sudah terinstal, jalankan `bash tahap1/apply-branding.sh` lalu reboot untuk
mengganti layar loading (Plymouth), nama menu GRUB, dan nama distro. Belum terverifikasi
di ISO ini; catat hasilnya di sini setelah diuji.
