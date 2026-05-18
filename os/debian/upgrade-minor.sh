#!/bin/sh

echo ">>> Upgrading version: $(cat /etc/debian_version)"

apt update
apt full-upgrade -y

echo ">>> New version: $(cat /etc/debian_version), rebooting"

reboot