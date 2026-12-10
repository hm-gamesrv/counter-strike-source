#!/bin/bash
set -euo pipefail

export LD_LIBRARY_PATH="/app/bin:/app/bin/linux64"

# RCON 密码取自环境变量，默认空串（等同不启用 rcon）
cd /app && exec /app/srcds_linux64 \
    -game cstrike \
    -insecure \
    -nomaster \
    -ip 0.0.0.0 \
    -port 27015 \
    +sv_lan 1 \
    +maxplayers 16 \
    +rcon_password "${RCON_PASSWORD:-}" \
    "$@"
