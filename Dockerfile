# =================
# Builder
# =================
FROM debian:trixie-slim AS builder

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates wget unzip \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/depot-downloader \
    && wget -qO /opt/depot-downloader/DepotDownloader-linux-x64.zip \
    https://github.com/SteamRE/DepotDownloader/releases/download/DepotDownloader_3.4.0/DepotDownloader-linux-x64.zip \
    && unzip /opt/depot-downloader/DepotDownloader-linux-x64.zip -d /opt/depot-downloader \
    && rm -f /opt/depot-downloader/DepotDownloader-linux-x64.zip

# 服务端文件通用内容(232330 232330)
# + Linux 平台二进制文件(232330 232336)
# + Steam 库(90 1006)
RUN set -e; \
    fetch() { for i in 1 2 3 4; do /opt/depot-downloader/DepotDownloader "$@" && return 0; echo "retry $i"; sleep 5; done; return 1; }; \
    fetch -os linux -validate -dir /app -app 232330 -depot 232330 -manifest 120014569776599625; \
    fetch -os linux -validate -dir /app -app 232330 -depot 232336 -manifest 943661550915847242; \
    fetch -os linux -validate -dir /app -app 90 -depot 1006 -manifest 4559160656493359681

# Metamod:Source + SourceMod
RUN wget -qO /tmp/mmsource.tar.gz \
    https://github.com/alliedmodders/metamod-source/releases/download/1.12.0.1231/mmsource-1.12.0-git1231-linux.tar.gz \
    && wget -qO /tmp/sourcemod.tar.gz \
    https://github.com/alliedmodders/sourcemod/releases/download/1.12.0.7265/sourcemod-1.12.0-git7265-linux.tar.gz \
    && mkdir -p /app/cstrike \
    && tar -xzf /tmp/mmsource.tar.gz -C /app/cstrike \
    && tar -xzf /tmp/sourcemod.tar.gz -C /app/cstrike \
    && rm -f /app/cstrike/addons/metamod.vdf \
    && rm -f /tmp/mmsource.tar.gz /tmp/sourcemod.tar.gz

# 本地覆盖：引擎二进制、配置、地图、启动器
COPY --chown=1000:1000 ["./patch/", "/app"]

RUN cp /app/linux64/steamclient.so /app/bin/linux64/steamclient.so \
    && chmod 755 /app/srcds_linux64 /app/srcds_run_64 /app/start-server.sh

# ===================
# 运行镜像
# ===================
FROM debian:trixie-slim AS base

ENV TZ=Asia/Shanghai \
    LANG=C.UTF-8

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd -g 1000 gamesrv \
    && useradd --create-home --uid 1000 --gid 1000 --shell /usr/sbin/nologin gamesrv

COPY --from=builder --chown=1000:1000 ["/app/linux64/steamclient.so", "/home/gamesrv/.steam/sdk64/steamclient.so"]
COPY --from=builder --chown=1000:1000 ["/app", "/app"]

EXPOSE 27015/udp 27015/tcp

WORKDIR /app
USER 1000:1000
CMD ["bash", "/app/start-server.sh", "+map", "de_dust2"]
