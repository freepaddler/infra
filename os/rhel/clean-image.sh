#!/bin/bash
set -e

echo ">>> Cleaning YUM/DNF cache..."
yum clean all || dnf clean all
rm -rf /var/cache/yum /var/cache/dnf

echo ">>> Removing old kernels..."
current_kernel=$(uname -r)
for k in $(rpm -q kernel); do
    [[ "$k" != *"$current_kernel"* ]] && echo "    Removing $k" && rpm -e --nodeps "$k"
done

echo ">>> Updating GRUB config..."
grub2-mkconfig -o /boot/grub2/grub.cfg
#if [ -d /sys/firmware/efi ]; then
#    grub2-mkconfig -o /boot/efi/EFI/centos/grub.cfg
#else
#    grub2-mkconfig -o /boot/grub2/grub.cfg
#fi

echo ">>> Removing old EFI boot entries..."
rm -f /boot/efi/EFI/centos/*-old.efi || true
rm -f /boot/efi/EFI/BOOT/*-old.efi || true

echo ">>> Removing machine identity..."
truncate -s0 /etc/machine-id
truncate -s0 /etc/hostid

echo ">>> Cleaning temporary files..."
rm -rf /tmp/* /var/tmp/*

echo ">>> Cleaning logs..."
find /var/log -type f -exec truncate -s 0 {} \;

echo ">>> Removing shell history..."
rm -f /root/.bash_history /home/*/.bash_history

echo ">>> Resetting network leases..."
rm -f /var/lib/dhclient/*

echo ">>> Zeroing out free space..."
dd if=/dev/zero of=/EMPTY bs=1M || true
sync
rm -f /EMPTY
sync

echo ">>> Done."

#poweroff
