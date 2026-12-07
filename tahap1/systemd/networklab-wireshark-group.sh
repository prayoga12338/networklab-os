#!/bin/bash
# Idempoten: aman dijalankan tiap boot.
getent group wireshark >/dev/null || exit 0
awk -F: '$3>=1000 && $3<60000 {print $1}' /etc/passwd | while read -r u; do
  id -nG "$u" | tr ' ' '\n' | grep -qx wireshark || usermod -aG wireshark "$u"
done
