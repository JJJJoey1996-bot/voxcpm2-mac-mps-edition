#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib_bootstrap.sh
source "${SCRIPT_DIR}/lib_bootstrap.sh"

ROOT_DIR="$(voxcpm_root_dir)"
TARGET_DIR="${VOXCPM_MODEL_DIR:-${ROOT_DIR}/models/VoxCPM2}"
SOURCE="${VOXCPM_DOWNLOAD_SOURCE:-hf}"
HF_REPO="${VOXCPM_HF_REPO:-openbmb/VoxCPM2}"
MODELSCOPE_REPO="${VOXCPM_MODELSCOPE_REPO:-OpenBMB/VoxCPM2}"
VENV_PYTHON="$(voxcpm_venv_python)"

mkdir -p "${TARGET_DIR}"

if [ -f "${TARGET_DIR}/config.json" ]; then
  echo "Model already exists at ${TARGET_DIR}"
  exit 0
fi

cd "${ROOT_DIR}"
voxcpm_export_runtime_env
voxcpm_ensure_venv
voxcpm_ensure_dependencies

case "${SOURCE}" in
  hf)
    echo "Downloading VoxCPM2 from Hugging Face into ${TARGET_DIR}"
    HF_REPO="${HF_REPO}" TARGET_DIR="${TARGET_DIR}" "${VENV_PYTHON}" - <<'PY'
import os
from huggingface_hub import snapshot_download

snapshot_download(
    repo_id=os.environ["HF_REPO"],
    local_dir=os.environ["TARGET_DIR"],
    local_dir_use_symlinks=False,
)
PY
    ;;
  modelscope|ms)
    echo "Downloading VoxCPM2 from ModelScope into ${TARGET_DIR}"
    MODELSCOPE_REPO="${MODELSCOPE_REPO}" TARGET_DIR="${TARGET_DIR}" "${VENV_PYTHON}" - <<'PY'
import os
from modelscope import snapshot_download

snapshot_download(
    os.environ["MODELSCOPE_REPO"],
    local_dir=os.environ["TARGET_DIR"],
)
PY
    ;;
  *)
    echo "Unsupported VOXCPM_DOWNLOAD_SOURCE: ${SOURCE}"
    echo "Use 'hf' or 'modelscope'."
    exit 1
    ;;
esac

echo "Model ready at ${TARGET_DIR}"
