#!/bin/sh
## install docs
apk add --update-cache --no-cache -t man \
    docs mandoc-apropos less
