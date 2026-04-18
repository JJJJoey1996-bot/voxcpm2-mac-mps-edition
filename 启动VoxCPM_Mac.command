#!/bin/bash
set -euo pipefail

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$DIR"

echo "[INFO] 入口已更新，正在转到 ./启动VoxCPM2_MacMPS版.command"
exec ./启动VoxCPM2_MacMPS版.command
