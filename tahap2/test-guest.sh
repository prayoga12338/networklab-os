#!/bin/sh
# Pengujian di DALAM sistem Buildroot (login sebagai root). Salin/ketik atau jalankan per baris.
echo "== banner login ==";  cat /etc/issue
echo "== hostname ==";       hostname
echo "== modul dimuat? ==";  lsmod | grep nl_pktstat || echo "modul BELUM dimuat"
echo "== /proc/nl_pktstat =="; cat /proc/nl_pktstat
echo "== buat lalu lintas ==";  ping -c 3 127.0.0.1 >/dev/null; cat /proc/nl_pktstat
echo "== program uji user-space =="; nl_pktstat_test; echo "exit=$?"
echo "== unload / load =="; rmmod nl_pktstat && echo "unload OK"; modprobe nl_pktstat && echo "load OK"
echo "== nftables =="; nft list ruleset | head -20
echo "== layanan =="; ps | grep -E "dnsmasq|dropbear" | grep -v grep
echo "== pengguna non-root =="; id netlab
