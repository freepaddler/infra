#!/bin/sh

set -eu

if [ -z "${MTP_PORT:-}" ]; then
    echo "MTP_PORT is required" >&2
    exit 1
fi

if [ -z "${SECRET:-}" ]; then
    echo "SECRET is required" >&2
    exit 1
fi

STATE_DIR="${STATE_DIR:-/var/lib/mtproxy}"
CONFIG_DIR="${CONFIG_DIR:-${STATE_DIR}/config}"
PID_FILE="${PID_FILE:-${STATE_DIR}/mtproxy.pid}"
PROXY_CONFIG_URL="${PROXY_CONFIG_URL:-https://core.telegram.org/getProxyConfig}"
PROXY_SECRET_URL="${PROXY_SECRET_URL:-https://core.telegram.org/getProxySecret}"
REFRESH_INTERVAL_SECONDS="${REFRESH_INTERVAL_SECONDS:-86400}"
STATS_PORT="${STATS_PORT:-8888}"
USER_NAME="${USER_NAME:-mtproxy}"

PROXY_CONFIG_FILE="${CONFIG_DIR}/proxy-multi.conf"
PROXY_SECRET_FILE="${CONFIG_DIR}/proxy-secret"

proxy_pid=""
refresh_pid=""

refresh_loop() {
    while :; do
        sleep "$REFRESH_INTERVAL_SECONDS"
        if curl -fsSL --retry 3 --connect-timeout 10 --max-time 60 "$PROXY_SECRET_URL" -o "${PROXY_SECRET_FILE}.tmp" \
            && curl -fsSL --retry 3 --connect-timeout 10 --max-time 60 "$PROXY_CONFIG_URL" -o "${PROXY_CONFIG_FILE}.tmp"; then
            mv "${PROXY_SECRET_FILE}.tmp" "$PROXY_SECRET_FILE"
            mv "${PROXY_CONFIG_FILE}.tmp" "$PROXY_CONFIG_FILE"
            chmod 0644 "$PROXY_SECRET_FILE" "$PROXY_CONFIG_FILE"
            if [ -n "$proxy_pid" ] && kill -0 "$proxy_pid" 2>/dev/null; then
                printf '%s Configs refreshed, sending HUP\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
                kill -HUP "$proxy_pid"
            fi
        else
            rm -f "${PROXY_SECRET_FILE}.tmp" "${PROXY_CONFIG_FILE}.tmp"
            printf '%s Config refresh failed, keeping current files\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
        fi
    done
}

stop_all() {
    if [ -n "$refresh_pid" ]; then
        kill "$refresh_pid" 2>/dev/null || true
        wait "$refresh_pid" 2>/dev/null || true
    fi

    if [ -n "$proxy_pid" ] && kill -0 "$proxy_pid" 2>/dev/null; then
        kill -TERM "$proxy_pid" 2>/dev/null || true
        wait "$proxy_pid" 2>/dev/null || true
    fi

    rm -f "$PID_FILE"
}

trap 'stop_all; exit 0' INT TERM

mkdir -p "$CONFIG_DIR"

if ! curl -fsSL --retry 3 --connect-timeout 10 --max-time 60 "$PROXY_SECRET_URL" -o "$PROXY_SECRET_FILE" \
    || ! curl -fsSL --retry 3 --connect-timeout 10 --max-time 60 "$PROXY_CONFIG_URL" -o "$PROXY_CONFIG_FILE"; then
    rm -f "$PROXY_SECRET_FILE" "$PROXY_CONFIG_FILE"
    printf '%s Initial config download failed\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" >&2
    exit 1
fi

chmod 0644 "$PROXY_SECRET_FILE" "$PROXY_CONFIG_FILE"

proxy_secret="${SECRET%% *}"
ad_tag="${AD_TAG:-}"
if [ -z "$ad_tag" ] && [ "$proxy_secret" != "$SECRET" ]; then
    ad_tag="${SECRET#* }"
fi

set -- /usr/local/bin/mtproto-proxy \
    -u "$USER_NAME" \
    -p "$STATS_PORT" \
    -H "$MTP_PORT" \
    -S "$proxy_secret" \
    --aes-pwd "$PROXY_SECRET_FILE" "$PROXY_CONFIG_FILE"

if [ -n "$ad_tag" ] && [ "$ad_tag" != "$proxy_secret" ]; then
    set -- "$@" -P "$ad_tag"
fi

"$@" &
proxy_pid="$!"
printf '%s\n' "$proxy_pid" > "$PID_FILE"

if [ "${REFRESH_INTERVAL_SECONDS}" -gt 0 ] 2>/dev/null; then
    refresh_loop &
    refresh_pid="$!"
fi

wait "$proxy_pid"
status="$?"
stop_all
exit "$status"
