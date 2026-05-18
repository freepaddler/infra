#!/bin/sh

## setup apple-laptop keyboard
# https:||wiki.debian.org/InstallingDebianOn/Apple/PageFragmentKeyboard
echo options hid_apple fnmode=2 iso_layout=0 > /etc/modprobe.d/apple_keyboard.conf
echo hid_apple > /etc/modules-load.d/apple_keyboard.conf
modprobe -r hid_apple
modprobe hid_apple

sed -ri '/^(\s*)(XKBMODEL=).*/{s||\1\2"apple_laptop"|;:a;n;ba;q}; $a\XKBMODEL="apple_laptop"' /etc/default/keyboard
sed -ri '/^(\s*)(XKBLAYOUT=).*/{s||\1\2"gb,ru"|;:a;n;ba;q}; $a\XKBLAYOUT="gb,ru"' /etc/default/keyboard
sed -ri '/^(\s*)(XKBVARIANT=).*/{s||\1\2"mac,mac"|;:a;n;ba;q}; $a\XKBVARIANT="mac,mac"' /etc/default/keyboard
sed -ri '/^(\s*)(XKBOPTIONS=).*/{s||\1\2"grp:ctrl_shift_toggle,grp_led:scroll"|;:a;n;ba;q}; $a\XKBOPTIONS="grp:ctrl_shift_toggle,grp_led:scroll"' /etc/default/keyboard
sed -ri '/^(\s*)(BACKSPACE=).*/{s||\1\2"guess"|;:a;n;ba;q}; $a\BACKSPACE="guess"' /etc/default/keyboard

systemctl restart keyboard-setup.service
setupcon

