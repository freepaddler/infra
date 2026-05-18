#!/bin/sh

set -e

user_name=vagrant
key_file=/tmp/vagrant-insecure.pub
user_home=$(getent passwd "$user_name" | cut -d: -f6)

if [ -z "$user_home" ]; then
    echo "user '$user_name' not found" >&2
    exit 1
fi

install -d -m 700 -o "$user_name" -g "$user_name" "$user_home/.ssh"
install -m 600 -o "$user_name" -g "$user_name" "$key_file" "$user_home/.ssh/authorized_keys"
