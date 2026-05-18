#!/bin/sh
apk_add="apk add --update-cache --no-cache"

$apk_add -t docker-install docker docker-cli-compose logrotate

cat << EOF > /etc/logrotate.d/docker
/var/log/docker.log {
	missingok
	notifempty
    nocreate
}
EOF

rc-update add docker default
rc-service cgroups start
rc-service docker restart

install -d -m 2775 -g docker /srv/docker

adduser chu docker || :
adduser vagrant docker || :
