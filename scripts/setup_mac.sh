#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib_bootstrap.sh
source "${SCRIPT_DIR}/lib_bootstrap.sh"

ROOT_DIR="$(voxcpm_root_dir)"
VENV_DIR="$(voxcpm_venv_dir)"

cd "${ROOT_DIR}"
voxcpm_export_runtime_env
voxcpm_ensure_venv
voxcpm_ensure_dependencies

if [ "${VOXCPM_AUTO_DOWNLOAD:-0}" = "1" ]; then
  "${ROOT_DIR}/scripts/download_model.sh"
fi

cat <<EOF

Mac environment is ready.

Next steps:
  ./启动VoxCPM2_MacMPS版.command
  或 ./scripts/run_webui_mac.sh

Download sources:
  Hugging Face: https://huggingface.co/openbmb/VoxCPM2
  ModelScope: https://modelscope.cn/models/OpenBMB/VoxCPM2

Tips:
  - 仓库默认不包含模型文件；首次启动时会自动下载到 ./models/VoxCPM2
  - 现在启动脚本会自动检测并修复缺失或失效的 .venv，项目改名或搬家后也能重新自愈。
  - Default startup uses PyTorch + MPS and prefers a local model directory for faster launches.
  - Set VOXCPM_DOWNLOAD_SOURCE=hf or VOXCPM_DOWNLOAD_SOURCE=modelscope before setup to choose the mirror.
EOF
