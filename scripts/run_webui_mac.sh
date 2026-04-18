#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib_bootstrap.sh
source "${SCRIPT_DIR}/lib_bootstrap.sh"

ROOT_DIR="$(voxcpm_root_dir)"
VENV_DIR="$(voxcpm_venv_dir)"
MODEL_DIR="${VOXCPM_MODEL_DIR:-${ROOT_DIR}/models/VoxCPM2}"
DEVICE="${VOXCPM_DEVICE:-mps}"
PYTHON_BIN_PATH="${VENV_DIR}/bin/python"

cd "${ROOT_DIR}"
voxcpm_export_runtime_env
"${ROOT_DIR}/scripts/setup_mac.sh"

if [ ! -f "${MODEL_DIR}/config.json" ]; then
  "${ROOT_DIR}/scripts/download_model.sh"
fi

if [ "${VOXCPM_MPS_PREFLIGHT:-1}" = "1" ] && [ "${DEVICE}" = "mps" ]; then
  if ! "${PYTHON_BIN_PATH}" "${ROOT_DIR}/scripts/check_mps.py" >/tmp/voxcpm-mps-check.json 2>&1; then
    echo "Warning: MPS self-check failed in this environment. Falling back to device=auto."
    echo "Run ./scripts/repair_mps.sh for a targeted torch reinstall."
    cat /tmp/voxcpm-mps-check.json
    DEVICE="auto"
  fi
fi

"${PYTHON_BIN_PATH}" app.py \
  --model-id "${VOXCPM_MODEL_ID:-${MODEL_DIR}}" \
  --modelscope-model-id "${VOXCPM_MODELSCOPE_REPO:-OpenBMB/VoxCPM2}" \
  --device "${DEVICE}" \
  --port "${VOXCPM_PORT:-8808}" \
  --no-optimize
