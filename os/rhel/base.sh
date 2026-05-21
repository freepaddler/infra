#!/bin/sh
## base setup for interactive use

dnf upgrade -y --refresh

# set locales
dnf install -y langpacks-ru langpacks-en
localectl set-locale LANG=en_US.UTF-8 LC_MESSAGES="POSIX" LC_TIME="POSIX" LC_NUMERIC="POSIX"

# time sync
sed -ri '/^([\s]*)(driftfile)\s*.*/{s||\1\2 /var/lib/chrony/drift|;:a;n;ba;q}; $a\driftfile /var/lib/chrony/drift' /etc/chrony.conf
sed -ri '/^([\s]*)(makestep)\s*.*/{s||\1\2 0.5 3|;:a;n;ba;q}; $a\makestep 0.5 3' /etc/chrony.conf
sed -ri '/^\s*rtcsync\b/{:a;n;ba;q}; $a\rtcsync' /etc/chrony.conf
sed -ri '/^([\s]*)(cmdport)\s*.*/{s||\1\2 0|;:a;n;ba;q}; $a\cmdport 0' /etc/chrony.conf

sed -ri '/^(\s*)server|pool/d' /etc/chrony.conf
sed -ri '/^(\s*)sourcedir/ s/^/#/' /etc/chrony.conf
echo "server time.vchu.net trust iburst" >> /etc/chrony.conf
echo "server time.cloudfare.com" >> /etc/chrony.conf
systemctl restart chronyd

# prefer ipv4 over ipv6
[ -f /etc/gai.conf ] || echo > /etc/gai.conf
sed -ri '/^([\s]*)(precedence ::ffff:0:0\/96)\s*.*/{s||\1\2 100|;:a;n;ba;q}; $a\precedence ::ffff:0:0/96 100' /etc/gai.conf

# global umask
sed -ri '/^[[:space:]#]*(UMASK)[[:space:]].*/{s||\1 0002|;:a;n;ba;q}; $a\UMASK 0002' /etc/login.defs
cat << EOF > /etc/profile.d/umask.sh
umask 0002
EOF

# disable selinux
setenforce 0 || :
sed -ri '/^([\s]*)(SELINUX=).*/{s||\1\2disabled|;:a;n;ba;q}; $a\SELINUX=disabled' /etc/selinux/config

# packages
dnf install -y \
    ca-certificates bash bash-completion sudo tmux vim-enhanced

# vm tools
dnf install -y virt-what
case $(virt-what) in
    vmware)
        dnf install -y \
            open-vm-tools
        systemctl enable vmtoolsd
        systemctl start vmtoolsd
        ;;
    *) ;;
esac
dnf remove -y virt-what

# post install steps
