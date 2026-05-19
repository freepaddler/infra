#!/bin/sh
set -e

echo "Cleaning pkg cache..."
pkg clean -ay

echo "Cleaning temp files..."
rm -rf /tmp/* /var/tmp/*

echo "Cleaning logs..."
find /var/log -type f -exec truncate -s 0 {} \;
rm -f /var/log/*.gz /var/log/*.0 /var/log/*.[0-9]

echo "Removing old kernel (if present)..."
rm -rf /boot/kernel.old

echo "Removing freebsd-update leftovers..."
rm -rf /var/db/freebsd-update/files/*
rm -f /var/db/freebsd-update/*-rollback
rm -rf /var/db/freebsd-update/install.*

echo "Removing UEFI old boot entries..."
rm -f /boot/efi/efi/freebsd/*-old.efi || :
rm -f /boot/efi/efi/boot/*-old.efi || :

#echo ">>> Removing documentation and examples..."
#rm -rf /usr/share/doc/* /usr/share/man/* /usr/share/info/* /usr/share/examples/*

echo ">>> Cleaning shell history..."
rm -f /root/.sh_history /home/*/.bash_history /home/*/.sh_history || :
truncate -s 0 /etc/motd.template

echo ">>> Resetting network leases..."
rm -f /var/db/dhclient.leases.*

echo ">>> Removing system identity files..."
rm -f /etc/hostid
rm -f /etc/machine-id

echo ">>> Zeroing out free space to improve box compression..."
dd if=/dev/zero of=/EMPTY bs=1M || true
sync
rm -f /EMPTY
sync

echo ">>> Done."

sleep 5
#poweroff

