#!/bin/sh
set -e

echo ">>> Cleaning APK cache..."
rm -rf /var/cache/apk/*

echo ">>> Removing machine identity..."
truncate -s0 /etc/machine-id
truncate -s0 /etc/hostid

echo ">>> Cleaning temporary files..."
rm -rf /tmp/* /var/tmp/*

echo ">>> Cleaning logs..."
find /var/log -type f -exec truncate -s 0 {} \;

echo ">>> Removing shell history..."
rm -f /root/.ash_history /home/*/.bash_history /home/*/.ash_history

echo ">>> Zeroing out free space..."
dd if=/dev/zero of=/EMPTY bs=1M || true
sync
rm -f /EMPTY
sync

echo ">>> Done."

#poweroff
