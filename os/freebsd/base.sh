#!/bin/sh

# console
cat << EOF >| /boot/loader.conf.d/console.conf
kern.vty=vt
hw.vga.textmode=0
EOF
sysrc keymap="ru.win"
sysrc keyrate="fast"

# mouse
sysrc moused_enable="YES"
sysrc allscreens_flags="-m on"
sysrc moused_flags="-3"

# set Shift+F12 (fkey24) to act as Scroll Lock in all vt keymaps
sed -i '' 's/fkey24/slock/' /usr/share/vt/keymaps/*

#use alternate screen
sed -r -i '' 's/^(xterm-new[^:]*).*/\1:te=\\E[?1049l:ti=\\E[?1049h:\\/' /usr/share/misc/termcap
cap_mkdb /usr/share/misc/termcap

# setup syslog
mkdir -p /usr/local/etc/newsyslog.conf.d
mkdir -p /usr/local/etc/syslog.d

# enable console log
cat <<EOF | ex -se /etc/syslog.conf > /dev/null
/#console.info/|.s/#//|x
EOF
cat <<EOF | ex -se /etc/newsyslog.conf > /dev/null
/console.log/|.s/J/JC/|x
EOF
service newsyslog restart && service syslogd reload

# create symlinks
ln -fs /usr/local/etc /letc
ln -fs /usr/local /lusr

truncate -s 0 /etc/motd

# global umask
sed -i '' 's/:umask=022:/:umask=0002:/' /etc/login.conf
cap_mkdb /etc/login.conf
mkdir -p /etc/profile.d
cat <<EOF >| /etc/profile.d/umask.sh
umask 0002
EOF

# cron tasks folder
mkdir -p /usr/local/bin/cron

# time sync
cat << EOF >| /etc/ntp.conf
server time.vchu.net prefer iburst
server time.cloudfare.com
restrict default limited kod nomodify notrap noquery nopeer
restrict source  limited kod nomodify notrap noquery
restrict 127.0.0.1
restrict ::1
leapfile "/var/db/ntpd.leap-seconds.list"
EOF
sysrc ntpd_enable="YES"
sysrc ntpd_sync_on_start="YES"
service ntpd restart

# packages
pkg install -y \
    ca_root_nss bash bash-completion bash-completion-freebsd vim sudo tmux

# vm tools
## vmware
if dmesg | grep -q '<VMware\ '; then
    pkg install -y open-vm-tools-nox11
    kldload fusefs
    echo 'fusefs_load="YES"' >| /boot/loader.conf.d/open-vm-tools.conf

    # automount shared folders
    mkdir -p /mnt/hgfs
    grep -q '^[[:space:]]*\.host:/[[:space:]]*/mnt/hgfs[[:space:]]*fusefs' /etc/fstab ||
      printf ".host:/\t/mnt/hgfs\tfusefs\trw,mountprog=/usr/local/bin/vmhgfs-fuse,allow_other\t0\t0\n" >> /etc/fstab
    ln -sf /mnt/hgfs/-vagrant /vagrant

    sysrc vmware_guest_kmod_enable="YES"
    sysrc vmware_guestd_enable="YES"
    service vmware-kmod start
    service vmware-guestd start
fi
## virtualbox
if dmesg | grep -q "<VBOX"; then
    pkg install -y virtualbox-ose-additions-nox11
    sysrc vboxguest_enable="YES"
    sysrc vboxservice_enable="YES"
fi
