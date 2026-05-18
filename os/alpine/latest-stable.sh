#!/bin/sh
## latest-stable

. /etc/os-release

cat << EOF > /etc/apk/repositories
http://dl-cdn.alpinelinux.org/alpine/latest-stable/main
http://dl-cdn.alpinelinux.org/alpine/latest-stable/community
EOF

rm -rf /var/cache/apk/*

echo ">>> Upgrading version: $VERSION_ID"

apk update
apk upgrade --self-upgrade-only
apk upgrade --available
apk fix

. /etc/os-release

echo ">>> New version: $VERSION_ID, rebooting"

reboot





