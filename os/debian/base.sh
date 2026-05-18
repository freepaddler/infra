#!/bin/sh
## base setup for interactive use

set -e

export DEBIAN_FRONTEND=noninteractive

apt update
apt full-upgrade -y
apt clean

# set locales
sed -ri "s/^[[:space:]#]*(en_US.UTF-8.*)/\1/g" /etc/locale.gen
sed -ri "s/^[[:space:]#]*(ru_RU.UTF-8.*)/\1/g" /etc/locale.gen
locale-gen
update-locale LANG=en_US.UTF-8 LC_TIME=POSIX LC_MESSAGES=POSIX LC_NUMERIC=POSIX

# time sync
mkdir -p /etc/systemd/timesyncd.conf.d
cat << EOF > /etc/systemd/timesyncd.conf.d/time.vchu.net.conf
[Time]
NTP=time.vchu.net
FallbackNTP=time.cloudfare.com
EOF
systemctl restart systemd-timesyncd.service

# prefer ipv4 over ipv6
[ -f /etc/gai.conf ] || echo > /etc/gai.conf
sed -ri '/^([\s]*)(precedence ::ffff:0:0\/96)\s*.*/{s||\1\2 100|;:a;n;ba;q}; $a\precedence ::ffff:0:0/96 100' /etc/gai.conf

# default permissions
sed -ri '/^[[:space:]#]*(UMASK)[[:space:]].*/{s||\1 0002|;:a;n;ba;q}; $a\UMASK 0002' /etc/login.defs
cat << EOF > /etc/profile.d/umask.sh
umask 0002
EOF

# packages
apt install -y \
    ca-certificates bash bash-completion sudo tmux vim

# vm tools
apt install -y virt-what
case $(virt-what) in
    vmware)
        apt install -y  \
            open-vm-tools
        systemctl enable open-vm-tools
        systemctl start open-vm-tools
        ;;
    qemu)
        apt install -y \
            qemu-guest-agent
        systemctl enable qemu-guest-agent
        systemctl start qemu-guest-agent
        ;;
    *)
        ;;
esac
apt remove -y virt-what

# post install steps
