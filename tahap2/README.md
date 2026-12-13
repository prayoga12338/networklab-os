# Tahap 2 - Sistem Buildroot NetworkLab-os (router/firewall mini)

Topik (asumsi: baris 1): x86_64, BusyBox init, paket kunci `nftables`, `dnsmasq`, `dropbear`,
modifikasi kernel **B1** (modul `/proc/nl_pktstat`). Token kelompok: **Kelompok2-IK25B-002**
(muncul di banner login `/etc/issue`, `/etc/motd`, dan keluaran modul).
Versi Buildroot: **2026.02** (kernel 6.18.7 pada `qemu_x86_64_defconfig`).
Kit ini belum pernah dibuild; catat hasil build pertama di bagian "Catatan build".

## Struktur (BR2_EXTERNAL)
```
tahap2/
  external.desc, external.mk, Config.in
  configs/networklab_router_defconfig      defconfig kelompok
  board/networklab/
    linux-netfilter.fragment               opsi kernel netfilter/nf_tables (tidak ada di config QEMU bawaan)
    users.table                            pengguna non-root netlab
    overlay/etc/                           motd, nftables.conf, dnsmasq.conf, init.d/S90networklab
  package/nl-pktstat/                      modul kernel B1
  package/nl-pktstat-test/                 program uji user-space
  setup-host.sh  build.sh  run.sh  test-guest.sh
```

## Langkah (host Ubuntu, RAM >= 8 GB, disk kosong >= 50 GB, bukan root)
1. `bash tahap2/setup-host.sh /jalur/buildroot-2026.02.tar.xz`
2. (opsional, untuk cache sumber) `make -C ~/buildroot-2026.02 O=~/br-out-networklab BR2_EXTERNAL=$PWD/tahap2 networklab_router_defconfig && make -C ~/br-out-networklab source`
3. `bash tahap2/build.sh`  (build pertama 30-90 menit, butuh internet)
4. `bash tahap2/run.sh`  -> login `root` / `netlab-root` atau `netlab` / `netlab`
5. Di dalam sistem, jalankan perintah pada `tahap2/test-guest.sh`.

## Pengukuran untuk Tahap 3 (bandingkan dengan konfigurasi bawaan)
- Ukuran kernel: `ls -l ~/br-out-networklab/images/bzImage`, lalu bandingkan dengan build
  `qemu_x86_64_defconfig` murni dan dengan kernel setelah `make linux-menuconfig` (kurangi fitur).
- RAM idle: `free -m` di dalam sistem; waktu boot: stempel waktu dari log serial QEMU.
- Simpan defconfig: `make -C ~/br-out-networklab savedefconfig BR2_DEFCONFIG=$PWD/tahap2/configs/networklab_router_defconfig`

## Catatan build
(isi setelah build pertama: versi, waktu, galat, dan perbaikannya)
