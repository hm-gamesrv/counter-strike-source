# Counter-Strike: Source Server

## 1. 简述

CS 起源插件服务器

**特点：**

- 添加 metamod / sourcemod 插件平台

**可用版本：**

| 镜像 tag | 说明           |
| -------- | -------------- |
| `latest` | CS 起源服务端 |

## 2. 资源占用信息

### 2.1. 端口

| 端口号 | 协议 | 说明         |
| ------ | ---- | ------------ |
| 27015  | UDP  | 游戏联机端口 |
| 27015  | TCP  | RCON 端口    |

## 3. 构建与运行

### 3.1. 构建并运行（Docker）

```bash
docker build --target base -t counter-strike-source:temp . && \
    docker run --rm -it \
        -p 27015:27015/udp \
        -p 27015:27015/tcp \
        counter-strike-source:temp
```

### 3.2. 运行服务器（Podman）

```bash
IMAGE=ghcr.io/hm-gamesrv/counter-strike-source:latest

if ! podman pull "$IMAGE"; then
    exit 1
fi

podman run --rm -it \
    --name counter-strike-source \
    --userns keep-id \
    --network pasta \
    -p 27015:27015/udp \
    -p 27015:27015/tcp \
    "$IMAGE"
```

## 4. 环境变量

| 变量 | 默认 | 说明 |
| --- | --- | --- |
| `RCON_PASSWORD` | 空串 | 作为 `+rcon_password` 传给服务端，为空时不启用 RCON |

```bash
docker run --rm -it \
    -e RCON_PASSWORD=<密码> \
    -p 27015:27015/udp \
    -p 27015:27015/tcp \
    counter-strike-source:temp
```

## 5. 模式

镜像默认启动参数为 `+map de_dust2`，即默认地图 de_dust2，不带任何 `gamemode` 配置。

| 文件 | 模式 | 要点 |
| --- | --- | --- |
| `gamemode_vanilla.cfg` | 原版 | 回合制、允许购买，先卸载死斗插件 |
| `gamemode_deathmatch.cfg` | 死斗 | 自动复活、忽略回合胜负，加载死斗插件 |
| `gamemode_versus.cfg` | 对枪 | 短回合、有限胜场，保留武器菜单 |

切换用 RCON 执行 `exec cfg/gamemode_<模式>.cfg`，密码为启动时设置的 `RCON_PASSWORD`。
