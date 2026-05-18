#!/bin/sh

## setup apple-laptop keyboard
sed -ri 's|^(.*)keymap=(.*)$|keymap="/usr/share/keymaps/xkb/gb-mac.map.gz"|g' /etc/conf.d/loadkeys
loadkeys /usr/share/keymaps/xkb/gb-mac.map.gz

