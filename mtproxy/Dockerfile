# syntax=docker/dockerfile:1

ARG DEBIAN_VERSION=bookworm
ARG MTPROXY_GIT_REF=master

FROM debian:${DEBIAN_VERSION}-slim AS build
ARG MTPROXY_GIT_REF

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates git make gcc g++ \
    libssl-dev zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
RUN git clone --depth=1 --branch "${MTPROXY_GIT_REF}" https://github.com/TelegramMessenger/MTProxy . \
    && make

FROM debian:${DEBIAN_VERSION}-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl tzdata \
    && rm -rf /var/lib/apt/lists/* \
    && useradd -r -M -s /usr/sbin/nologin mtproxy \
    && mkdir -p /var/lib/mtproxy \
    && chown -R mtproxy:mtproxy /var/lib/mtproxy

COPY --from=build /src/objs/bin/mtproto-proxy /usr/local/bin/mtproto-proxy
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN chmod 0755 /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
