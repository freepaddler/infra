#!/bin/sh

echo ">>> Update started"

dnf clean -y all
dnf update -y

echo ">>> Update finished, rebooting"

reboot

