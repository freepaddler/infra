#!/bin/sh
set -e

freebsd-version -kru

# patch
freebsd-update fetch

# minor (14.1->14.2), major (14->15)
freebsd-update -r 14.2-RELEASE upgrade

freebsd-update install
reboot
freebsd-update install

# patch, minor 14.1->14.2
pkg update
pkg upgrade -y

# major 14->15
sudo pkg-static install -f pkg
sudo pkg upgrade -f -y

freebsd-update install
freebsd-version -kru

