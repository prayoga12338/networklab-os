# NetworkLab-os - Tahap 1 (Kelompok 1: Distro Lab Jaringan)

Distro kustom berbasis **Xubuntu 24.04 LTS (XFCE)** dibangun dengan **Cubic**.
Tagline: *Learn . Experiment . Connect*

## Isi repositori
```
tahap1/
  customize.sh            skrip kustomisasi (dijalankan di chroot Cubic)
  packages-install.txt    20 paket + alasan pemilihan
  packages-remove.txt     paket yang dihapus
  overlay-firstlogin.sh   skrip yang jalan saat pertama kali login
  assets/                 logo dan wallpaper
tahap2/                   (diisi pada Tahap 2)
```

## Langkah build dari nol
Host: Ubuntu 22.04/24.04 (RAM >= 8 GB, disk >= 50 GB).

1. `sudo apt-add-repository universe && sudo apt-add-repository ppa:cubic-wizard/release`
   lalu `sudo apt update && sudo apt install cubic`
2. Unduh **Xubuntu 24.04.x desktop amd64 ISO** dari xubuntu.org ke folder kosong, mis. `~/cubic-networklab`.
3. Jalankan **Cubic**, pilih folder proyek tadi, pilih ISO Xubuntu.
   Isi: Name `networklab`, Filename `NetworkLab-os-amd64`, Volume label `NetworkLab-os`,
   Release `1.0`, URL bebas. Klik Next sampai masuk terminal chroot.
4. Salin folder kit ke chroot: ikon *Copy* di panel kiri terminal Cubic,
   pilih folder `networklab-os-kit`. Lokasi di chroot: `/root/networklab-os-kit`.
5. Di terminal chroot Cubic:
   ```
   bash /root/networklab-os-kit/tahap1/customize.sh
   ```
   Tunggu sampai muncul `SELESAI` (cek `/root/paket-gagal.txt`).
6. Next -> halaman *Packages*: biarkan (penghapusan sudah dilakukan skrip).
7. Next -> *Compression*: pilih **xz** (ukuran ISO terkecil) -> Generate.
8. Hasil: `~/cubic-networklab/NetworkLab-os-amd64.iso`.

## Uji di VirtualBox
- VM baru: Type Linux, Ubuntu (64-bit), RAM 4096 MB, CPU 2, disk 25 GB,
  Display 128 MB + 3D off bila layar hitam, Network NAT.
- Boot ISO -> sesi live (pengguna `networklab`) -> klik **Install** -> selesai ->
  cabut ISO -> reboot -> login.

## Memenuhi rubrik Tahap 1
| Ketentuan | Lokasi |
|---|---|
| >= 10 paket + alasan | `packages-install.txt` (20 paket) |
| Hapus paket tak perlu | `packages-remove.txt` |
| XFCE, wallpaper, logo, nama | basis Xubuntu; langkah 4-5 `customize.sh` |
| Bahasa, zona waktu, user awal, skrip first-login | langkah 6-7 `customize.sh` |
| Reproducible | README ini + seluruh berkas di repo |

## Git
```
git init && git add . && git commit -m "Tahap 1: kit build NetworkLab-os"
```
Setiap anggota commit bagiannya sendiri (mis. paket, branding, dokumentasi).
