#!/bin/sh

# setup console font
sed -ri '/^(\s*)(CHARMAP=).*/{s||\1\2"UTF-8"|;:a;n;ba;q}; $a\CHARMAP="UTF-8"' /etc/default/console-setup
sed -ri '/^(\s*)(CODESET=).*/{s||\1\2"Uni1"|;:a;n;ba;q}; $a\CODESET="Uni1"' /etc/default/console-setup
sed -ri '/^(\s*)(FONTFACE=).*/{s||\1\2"VGA"|;:a;n;ba;q}; $a\FONTFACE="VGA"' /etc/default/console-setup
sed -ri '/^(\s*)(FONTSIZE=).*/{s||\1\2"8x16"|;:a;n;ba;q}; $a\FONTSIZE="8x16"' /etc/default/console-setup
systemctl restart console-setup.service

# setup keyboard
sed -ri '/^(\s*)(XKBMODEL=).*/{s||\1\2"pc105"|;:a;n;ba;q}; $a\XKBMODEL="pc105"' /etc/default/keyboard
sed -ri '/^(\s*)(XKBLAYOUT=).*/{s||\1\2"us,ru"|;:a;n;ba;q}; $a\XKBLAYOUT="us,ru"' /etc/default/keyboard
sed -ri '/^(\s*)(XKBVARIANT=).*/{s||\1\2","|;:a;n;ba;q}; $a\XKBVARIANT=","' /etc/default/keyboard
sed -ri '/^(\s*)(XKBOPTIONS=).*/{s||\1\2"grp:ctrl_shift_toggle,grp_led:scroll"|;:a;n;ba;q}; $a\XKBOPTIONS="grp:ctrl_shift_toggle,grp_led:scroll"' /etc/default/keyboard
sed -ri '/^(\s*)(BACKSPACE=).*/{s||\1\2"guess"|;:a;n;ba;q}; $a\BACKSPACE="guess"' /etc/default/keyboard


systemctl restart keyboard-setup.service
setupcon