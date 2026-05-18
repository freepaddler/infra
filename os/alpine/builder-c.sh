#!/bin/sh
## install network tools
apk_add="apk add --update-cache --no-cache"

apk add --update-cache --no-cache -t build-c \
    build-base linux-headers autoconf automake cmake libconfig-dev libtool glib-dev gcompat openssl-dev git