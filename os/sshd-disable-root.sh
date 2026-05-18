#!/bin/sh

echo ">>> disable root ssh login"
sed -i.bak '/^[[:space:]]*PermitRootLogin/ s/^/#/' /etc/ssh/sshd_config && rm -f /etc/ssh/sshd_config.bak