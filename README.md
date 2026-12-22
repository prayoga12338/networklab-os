
# NetworkLab-os Tahap 2 (Buildroot)

Kelompok 2 - IK25B - Token: Kelompok2-IK25B-002

## Cara build

1. Unduh buildroot-2026.02 dan ekstrak.

2. Salin overlay/ dan patches/ ke board/networklab/ di dalam folder Buildroot.

3. cp networklab_defconfig configs/ && make networklab_defconfig

4. make -j2

5. Hasil: output/images/disk.img (konversi ke VDI untuk VirtualBox, pasang di pengendali IDE)

## Isi
- Paket jaringan: iptables, iproute2, dnsmasq, tcpdump

- Patch kernel 6.12.47: mencetak token ke dmesg

- Banner login: overlay/etc/issue dan motd


## Build dari defconfig (dijalankan di folder buildroot-2026.02)

    make BR2_EXTERNAL=/path/networklab-os/external BR2_DEFCONFIG=/path/networklab-os/networklab_defconfig defconfig
    make

## Menjalankan di QEMU

    ./run.sh [path/ke/disk.img]

