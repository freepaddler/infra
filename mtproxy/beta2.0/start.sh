#!/bin/bash
set -e

if [ -n "$DEBUG" ]; then
    set -x
fi

mkdir -p /data

WORKERS="${WORKERS:-2}"

echo "####"
echo "#### Telegram Proxy"
echo "####"
echo

if [ -z "$SECRET" ]; then
    echo "[F] SECRET is required."
    exit 1
fi

if [ -z "$PUBLIC_IP" ]; then
    echo "[F] PUBLIC_IP is required."
    exit 1
fi

if echo "$SECRET" | grep -qE '^[0-9a-fA-F]{32}(,[0-9a-fA-F]{32}){,15}$'; then
    SECRET="$(echo "$SECRET" | tr '[:upper:]' '[:lower:]')"
    echo "$SECRET" > /data/secret
else
    echo '[F] Bad secret format: should be 32 hex chars for every secret; secrets should be comma-separated.'
    exit 1
fi

TAG_CMD=()
if [ -n "$TAG" ]; then
    if echo "$TAG" | grep -qE '^[0-9a-fA-F]{32}$'; then
        TAG="$(echo "$TAG" | tr '[:upper:]' '[:lower:]')"
        TAG_CMD=(-P "$TAG")
        echo "[+] Using tag: $TAG"
    else
        echo '[F] Bad tag format: should be 32 hex chars.'
        exit 1
    fi
fi

curl -s https://core.telegram.org/getProxyConfig -o /etc/telegram/backend.conf || {
    echo '[F] Cannot download proxy configuration from Telegram servers.'
    exit 2
}
CONFIG=/etc/telegram/backend.conf

INTERNAL_IP="$(hostname -i | awk '{print $1}')"
if [ -z "$INTERNAL_IP" ]; then
    echo "[F] Cannot determine internal IP address."
    exit 4
fi

if [ -n "$RESTART_INTERVAL" ]; then
    (
        sleep "$RESTART_INTERVAL"
        echo "[+] Restart interval reached, stopping container."
        kill -TERM 1
    ) &
fi

SECRET_CMD=()
I=1
echo "[*] Final configuration:"
while IFS= read -r S; do
    SECRET_CMD+=(-S "$S")
    echo "[*]   Secret $I: $S"
    echo "[*]   tg:// link for secret $I auto configuration: tg://proxy?server=${PUBLIC_IP}&port=443&secret=${S}"
    echo "[*]   t.me link for secret $I: https://t.me/proxy?server=${PUBLIC_IP}&port=443&secret=${S}"
    I=$((I + 1))
done < <(echo "$SECRET" | tr ',' '\n')

[ -n "$TAG" ] && echo "[*]   Tag: $TAG" || echo "[*]   Tag: no tag"
echo "[*]   Public IP: $PUBLIC_IP"
echo "[*]   Internal IP: $INTERNAL_IP"
echo "[*]   Make sure to fix the links in case you run the proxy on a different port."
echo
echo '[+] Starting proxy...'
sleep 1

exec /usr/local/bin/mtproto-proxy \
    -p 2398 \
    -H 443 \
    -M "$WORKERS" \
    -C 60000 \
    --aes-pwd /etc/telegram/hello-explorers-how-are-you-doing \
    -u root "$CONFIG" \
    --allow-skip-dh \
    --http-stats \
    --nat-info "$INTERNAL_IP:$PUBLIC_IP" \
    "${SECRET_CMD[@]}" \
    "${TAG_CMD[@]}"
