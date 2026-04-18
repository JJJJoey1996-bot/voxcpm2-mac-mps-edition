# VoxCPM2 Mac MPS Edition

Recommended repo name for publishing: `voxcpm2-mac-mps-edition`

This fork is now focused on a single stable path: `PyTorch + MPS` on Apple Silicon.

## What changed

- Removes the experimental MLX runtime path and keeps one inference backend.
- Uses local model directories by default for faster repeated startup.
- Adds a reusable download script with two sources:
  - Hugging Face: `openbmb/VoxCPM2`
  - ModelScope: `OpenBMB/VoxCPM2`
- Keeps the richer WebUI for voice design, controllable cloning, and ultimate cloning.

## Quick start

```bash
./启动VoxCPM2_MacMPS版.command
```

Open `http://127.0.0.1:8808` after startup.

If you prefer terminal commands:

```bash
./scripts/run_webui_mac.sh
```

## Download sources

- Hugging Face: [openbmb/VoxCPM2](https://huggingface.co/openbmb/VoxCPM2)
- ModelScope: [OpenBMB/VoxCPM2](https://modelscope.cn/models/OpenBMB/VoxCPM2)

## One-command download

```bash
./scripts/download_model.sh
```

Optional environment variables:

```bash
VOXCPM_DOWNLOAD_SOURCE=hf
VOXCPM_DOWNLOAD_SOURCE=modelscope
VOXCPM_MODEL_DIR=/absolute/path/to/VoxCPM2
```

## Startup notes

- Default startup uses `--device mps`.
- Default startup points `--model-id` at `./models/VoxCPM2` once downloaded.
- If the local model directory is missing, the launcher automatically downloads it at startup.
- `scripts/setup_mac.sh` now focuses on environment bootstrap only and does not download model weights unless you explicitly set `VOXCPM_AUTO_DOWNLOAD=1`.
- The launcher now self-heals missing or stale `.venv` environments. If the project folder is renamed, moved elsewhere, or copied to another Mac, it will recreate or repair the environment as needed.
- `uv` is optional. If present, it is used to speed up installs; otherwise the scripts fall back to standard `venv + pip`.
- The startup path no longer depends on activating `.venv` or on `hf`/`modelscope` shell entrypoints, which makes folder moves much safer.
- For GitHub publishing, keep `models/` out of the repository and let the launcher fetch weights on first run.

## MPS self-check and repair

Check whether PyTorch can really use the Apple GPU:

```bash
.venv/bin/python scripts/check_mps.py
```

If `mps_available` is `false`, try a targeted reinstall:

```bash
./scripts/repair_mps.sh
```

The repair script reinstalls `torch` and `torchaudio`, then reruns the MPS self-check.
