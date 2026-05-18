#!/bin/bash
set -e

echo "Removing machine identity..."
truncate -s0 /etc/machine-id
truncate -s0 /etc/hostid

echo "Cleaning APT cache..."
apt clean
apt autoremove -y --purge
rm -rf /var/lib/apt/lists/*

echo ">>> Removing old EFI boot entries..."
rm -f /boot/efi/EFI/centos/*-old.efi || true
rm -f /boot/efi/EFI/BOOT/*-old.efi || true

echo ">>> Cleaning temporary files..."
rm -rf /tmp/* /var/tmp/*

echo ">>> Cleaning logs..."
find /var/log -type f -exec truncate -s 0 {} \;

echo ">>> Removing shell history..."
rm -f /root/.bash_history /home/*/.bash_history

echo ">>> Resetting network leases..."
rm -f /var/lib/dhcp/*

echo ">>> Zeroing out free space..."
dd if=/dev/zero of=/EMPTY bs=1M || true
sync
rm -f /EMPTY
sync

echo ">>> Done. Poweroff..."

#poweroff
