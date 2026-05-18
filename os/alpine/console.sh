#!/bin/sh

# console font and keyboard
apk add --update-cache --no-cache -t ru_kbd \
    kbd kbd-misc kbd-legacy
sed -ri 's/^(.*)unicode=(.*)$/unicode="YES"/g' /etc/rc.conf
sed -ri 's/^(.*)consolefont=(.*)$/consolefont="LatArCyrHeb-16.psfu.gz"/g' /etc/conf.d/consolefont
sed -ri 's/^(.*)consoletranslation=(.*)$/consoletranslation="none"/g' /etc/conf.d/consolefont
sed -ri 's|^(.*)keymap=(.*)$|keymap="/usr/share/keymaps/legacy/i386/qwerty/ruwin_ct_sh-UTF-8.map.gz"|g' /etc/conf.d/loadkeys
rc-update add consolefont boot
rc-service consolefont start
rc-update add loadkeys boot
rc-service loadkeys start