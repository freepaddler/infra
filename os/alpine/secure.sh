#!/bin/sh
## secure options
apk_add="apk add --update-cache --no-cache"

# setup syslog
echo 'SYSLOGD_OPTS="-t -s 40960 -b 10"' >| /etc/conf.d/syslog
rc-service syslog restart

# log logins
$apk_add utmps logrotate
setup-utmp

# remove root login from ssh
sed -ri 's/(^[[:space:]#]*)PermitRootLogin(.*)$/PermitRootLogin no/g' /etc/ssh/sshd_config

# sshguard
$apk_add sshguard
# shellcheck disable=SC2174
mkdir -p -m 755 /var/db
touch /var/db/sshguard.blacklist
iptables  -N sshguard
ip6tables -N sshguard
cat <<EOF >| /etc/sshguard.conf
BACKEND="/usr/libexec/sshg-fw-iptables"
FILES="/var/log/messages"
THRESHOLD=70
BLOCK_TIME=120
DETECTION_TIME=2880
BLACKLIST_FILE="200:/var/lib/sshguard.blacklist"
WHITELIST_FILE="/etc/sshguard.whitelist"
EOF
[ -f /etc/sshguard.whitelist ] || touch /etc/sshguard.whitelist
rc-update add sshguard default
rc-service sshguard restart
