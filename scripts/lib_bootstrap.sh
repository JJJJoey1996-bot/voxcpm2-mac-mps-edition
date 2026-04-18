#!/usr/bin/env bash

set -euo pipefail

voxcpm_root_dir() {
  cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd
}

voxcpm_venv_dir() {
  local root_dir
  root_dir="$(voxcpm_root_dir)"
  printf '%s\n' "${VOXCPM_VENV_DIR:-${root_dir}/.venv}"
}

voxcpm_print() {
  printf '%s\n' "$*"
}

voxcpm_find_python() {
  local requested="${PYTHON_BIN:-}"
  local candidates=()
  local candidate

  if [ -n "${requested}" ]; then
    candidates+=("${requested}")
  fi
  candidates+=(python3.12 python3.11 python3.10 python3 python)

  for candidate in "${candidates[@]}"; do
    if ! command -v "${candidate}" >/dev/null 2>&1; then
      continue
    fi
    if "${candidate}" -c 'import sys; raise SystemExit(0 if (3, 10) <= sys.version_info[:2] < (3, 13) else 1)' >/dev/null 2>&1; then
      printf '%s\n' "${candidate}"
      return 0
    fi
  done

  return 1
}

voxcpm_venv_python() {
  local venv_dir
  venv_dir="$(voxcpm_venv_dir)"
  printf '%s\n' "${venv_dir}/bin/python"
}

voxcpm_venv_is_usable() {
  local venv_python
  venv_python="$(voxcpm_venv_python)"
  [ -x "${venv_python}" ] || return 1
  "${venv_python}" -c 'import sys; raise SystemExit(0 if sys.prefix else 1)' >/dev/null 2>&1
}

voxcpm_backup_stale_venv() {
  local venv_dir backup_dir timestamp
  venv_dir="$(voxcpm_venv_dir)"
  [ -e "${venv_dir}" ] || return 0

  timestamp="$(date +%Y%m%d-%H%M%S)"
  backup_dir="${venv_dir}.backup-${timestamp}"
  mv "${venv_dir}" "${backup_dir}"
  voxcpm_print "[*] 检测到旧的或不可用的虚拟环境，已备份到 ${backup_dir}"
}

voxcpm_export_runtime_env() {
  local root_dir
  root_dir="$(voxcpm_root_dir)"
  export PYTORCH_ENABLE_MPS_FALLBACK=1
  export PYTHONPATH="${root_dir}/src${PYTHONPATH:+:${PYTHONPATH}}"
}

voxcpm_dependency_check() {
  local root_dir venv_python
  root_dir="$(voxcpm_root_dir)"
  venv_python="$(voxcpm_venv_python)"

  VOXCPM_ROOT_DIR="${root_dir}" PYTHONPATH="${root_dir}/src${PYTHONPATH:+:${PYTHONPATH}}" "${venv_python}" - <<'PY'
import importlib
import os
import sys

root_dir = os.environ["VOXCPM_ROOT_DIR"]
if root_dir not in sys.path:
    sys.path.insert(0, os.path.join(root_dir, "src"))

modules = [
    "gradio",
    "numpy",
    "soundfile",
    "torch",
    "torchaudio",
    "transformers",
    "huggingface_hub",
    "voxcpm.runtime",
]
for name in modules:
    importlib.import_module(name)
PY
}

voxcpm_install_with_pip() {
  local root_dir venv_python
  root_dir="$(voxcpm_root_dir)"
  venv_python="$(voxcpm_venv_python)"

  "${venv_python}" -m pip install --upgrade pip setuptools wheel
  "${venv_python}" -m pip install "${root_dir}"
}

voxcpm_install_with_uv() {
  local root_dir venv_python
  root_dir="$(voxcpm_root_dir)"
  venv_python="$(voxcpm_venv_python)"

  uv pip install --python "${venv_python}" --upgrade pip setuptools wheel
  uv pip install --python "${venv_python}" "${root_dir}"
}

voxcpm_ensure_venv() {
  local root_dir venv_dir python_cmd
  root_dir="$(voxcpm_root_dir)"
  venv_dir="$(voxcpm_venv_dir)"

  if voxcpm_venv_is_usable; then
    return 0
  fi

  python_cmd="$(voxcpm_find_python || true)"
  if [ -z "${python_cmd}" ]; then
    voxcpm_print "[ERROR] 未找到 Python 3.10 - 3.12。"
    voxcpm_print "请先安装 Python 3.11，或安装 uv 后执行: uv python install 3.11"
    return 1
  fi

  if [ -e "${venv_dir}" ]; then
    voxcpm_backup_stale_venv
  fi

  voxcpm_print "[*] 使用 ${python_cmd} 创建虚拟环境..."
  "${python_cmd}" -m venv "${venv_dir}"
}

voxcpm_ensure_dependencies() {
  if voxcpm_dependency_check >/dev/null 2>&1; then
    return 0
  fi

  voxcpm_print "[*] 正在安装或修复项目依赖..."
  if command -v uv >/dev/null 2>&1; then
    voxcpm_install_with_uv
  else
    voxcpm_install_with_pip
  fi

  voxcpm_dependency_check >/dev/null
}

