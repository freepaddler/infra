#!/bin/sh
## install network tools
apk add --update-cache --no-cache -t net \
    iproute2 tcpdump drill inetutils-telnet curl
