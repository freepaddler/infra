#!/bin/sh
## base setup for interactive use

# apk without cache
apk_add="apk add --update-cache --no-cache"

# setup repositories
sed -i '/edge/d' /etc/apk/repositories
sed -ri 's/^#(.*community.*)$/\1/' /etc/apk/repositories

# setup syslog
echo 'SYSLOGD_OPTS="-t -s 10240 -b 10"' >| /etc/conf.d/syslog
rc-service syslog restart

# enable unicode support
sed -ri 's/^(.*)unicode=(.*)$/unicode="YES"/g' /etc/rc.conf

# set locales
$apk_add musl-locales musl-locales-lang -t locale
cat <<EOF >|/etc/profile.d/locale.sh
export CHARSET=UTF-8
export LANG=ru_RU.UTF-8
export LC_CTYPE=ru_RU.UTF-8
export LC_COLLATE=ru_RU.UTF-8
export LC_MESSAGES=POSIX
export LC_TIME=POSIX
export LC_NUMERIC=POSIX
EOF

# chrony
if [ -x /etc/init.d/chronyd ] && ! grep -q "^allow" /etc/chrony/chrony.conf; then
    sed -ri 's/^(.*)FAST_STARTUP=(.*)$/FAST_STARTUP=yes/g' /etc/conf.d/chronyd
    cat <<EOF >| /etc/chrony/chrony.conf
server time.vchu.net trust iburst
server time.cloudfare.com
driftfile /var/lib/chrony/drift
makestep 1.0 3
rtcsync
cmdport 0
EOF
    rc-service chronyd restart
fi

# prefer ipv4 over ipv6
[ -f /etc/gai.conf ] || echo > /etc/gai.conf
sed -ri '/^([\s]*)(precedence ::ffff:0:0\/96)\s*.*/{s||\1\2 100|;:a;n;ba;q}; $a\precedence ::ffff:0:0/96 100' /etc/gai.conf

# default permissions
if [ -f /etc/login.defs ]; then
    sed -ri '/^[[:space:]#]*(UMASK)[[:space:]].*/{s||\1 0002|;:a;n;ba;q}; $a\UMASK 0002' /etc/login.defs
fi
cat <<EOF > /etc/profile.d/umask.sh
umask 0002
EOF

# packages
$apk_add -t base \
    ca-certificates zsh zsh-completions bash bash-completion vim sudo tmux chezmoi

# vm tools
$apk_add virt-what
case $(virt-what) in
    vmware)
        $apk_add -t vm \
            open-vm-tools-plugins-all fuse3 logrotate
        modprobe fuse
        rc-update add open-vm-tools boot
        service open-vm-tools start
        # fix poweroff bug
        mkdir -p /etc/vmware-tools/scripts/poweroff-vm-default.d
        echo poweroff > /etc/vmware-tools/scripts/poweroff-vm-default.d/99-poweroff
        chmod 774 /etc/vmware-tools/scripts/poweroff-vm-default.d/99-poweroff
        echo fuse > /etc/modules-load.d/open-vm-tools.conf
        ;;
    *)
        ;;
esac
apk del virt-what

# post install steps


