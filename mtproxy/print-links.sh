#!/bin/sh

set -eu

env_file=${1:-.env}

if [ ! -f "$env_file" ]; then
    echo "Env file not found: $env_file" >&2
    exit 1
fi

hostname=$(awk -F= '$1=="HOSTNAME"{sub(/^[[:space:]]+/, "", $2); sub(/[[:space:]]+$/, "", $2); print $2}' "$env_file")
port=$(awk -F= '$1=="MTP_PORT"{sub(/^[[:space:]]+/, "", $2); sub(/[[:space:]]+$/, "", $2); print $2}' "$env_file")
secret_line=$(awk -F= '$1=="SECRET"{sub(/^[[:space:]]+/, "", $2); sub(/[[:space:]]+$/, "", $2); print $2}' "$env_file")

if [ -z "$hostname" ]; then
    echo "HOSTNAME is missing in $env_file" >&2
    exit 1
fi

if [ -z "$port" ]; then
    echo "MTP_PORT is missing in $env_file" >&2
    exit 1
fi

if [ -z "$secret_line" ]; then
    echo "SECRET is missing in $env_file" >&2
    exit 1
fi

case "$secret_line" in
    \"*\") secret_line=${secret_line#\"}; secret_line=${secret_line%\"} ;;
esac

for secret in $secret_line; do
    printf 'tg://proxy?server=%s&port=%s&secret=%s\n' "$hostname" "$port" "$secret"
    printf 'https://t.me/proxy?server=%s&port=%s&secret=%s\n' "$hostname" "$port" "$secret"
done
