#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib_bootstrap.sh
source "${SCRIPT_DIR}/lib_bootstrap.sh"

ROOT_DIR="$(voxcpm_root_dir)"
VENV_DIR="$(voxcpm_venv_dir)"
VENV_PYTHON="${VENV_DIR}/bin/python"

cd "${ROOT_DIR}"
voxcpm_export_runtime_env
voxcpm_ensure_venv
voxcpm_ensure_dependencies

echo "Reinstalling torch and torchaudio to recover MPS support..."
if command -v uv >/dev/null 2>&1; then
  uv pip install --python "${VENV_PYTHON}" --upgrade --reinstall torch torchaudio
else
  "${VENV_PYTHON}" -m pip install --upgrade --force-reinstall torch torchaudio
fi

echo
echo "Running MPS self-check..."
"${VENV_DIR}/bin/python" "${ROOT_DIR}/scripts/check_mps.py"
