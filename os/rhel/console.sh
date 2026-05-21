#!/bin/sh

# setup console font
sed -ri '/^([\s]*)(FONT=)\s*.*/{s||\1\2LatArCyrHeb-16|;:a;n;ba;q}; $a\FONT=LatArCyrHeb-16' /etc/vconsole.conf
setfont LatArCyrHeb-16

# setup keyboard
localectl set-keymap ruwin_ct_sh-UTF-8
