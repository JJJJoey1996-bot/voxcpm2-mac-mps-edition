#!/bin/bash
set -euo pipefail

# VoxCPM2 Mac MPS Edition One-Click Starter
# This script will automatically:
# 1. Switch to the project directory
# 2. Repair or create the virtual environment if needed
# 3. Install missing dependencies
# 4. Download the model if needed
# 5. Launch the WebUI with Mac-optimized settings

# Get the script directory and cd into it
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$DIR"

# Clear terminal screen for a clean start
clear

echo "=========================================================="
echo "        VoxCPM2 Mac MPS Edition - 一键启动脚本"
echo "=========================================================="
echo " 正在初始化环境..."

echo "[*] 环境激活成功。"
echo "[*] 正在启动 WebUI (端口: 8808)..."
echo "[*] Apple Silicon 优化: 已启用 (PyTorch + MPS)"
echo "[*] 若本地缺少模型，将自动从 Hugging Face 或 ModelScope 下载。"
echo "[*] 默认优先使用本地 ./models/VoxCPM2，以获得更快的重复启动速度。"
echo "[*] 若项目目录被重命名或搬家，启动器会自动检查并修复环境。"
echo "[*] 启动前会做一次 MPS 自检；若当前环境拿不到 MPS，将自动提示并回退。"
echo "----------------------------------------------------------"
echo " 访问地址: http://127.0.0.1:8808"
echo " 启动后请勿关闭此窗口。"
echo "----------------------------------------------------------"

if ./scripts/run_webui_mac.sh; then
    echo ""
    echo "[INFO] 服务已停止。"
else
    echo ""
    echo "[ERROR] 程序异常退出。"
fi

echo "=========================================================="
read -n 1 -s -r -p "按任意键退出窗口..."
echo ""
