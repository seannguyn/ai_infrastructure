#!/usr/bin/env bash
# Prepare/verify a fresh Ubuntu GPU VM (AWS DLAMI or Nebius cuda image) for the labs.
# Idempotent: only installs what's missing.
#   - checks the NVIDIA driver
#   - installs Docker (docker.io) if missing
#   - installs + configures the NVIDIA Container Toolkit if missing
#   - runs a GPU container smoke test
#   - suggests a compatible NGC PyTorch tag
set -euo pipefail

echo "=== 1. NVIDIA driver ==="
if ! command -v nvidia-smi >/dev/null 2>&1; then
  echo "nvidia-smi not found. Use a GPU image with drivers (AWS DLAMI base / Nebius ubuntu24.04-cuda13.0)." >&2
  exit 1
fi
nvidia-smi --query-gpu=index,name,driver_version,memory.total,compute_cap --format=csv
DRIVER_MAJOR=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader | head -1 | cut -d. -f1)
CUDA_MAX=$(nvidia-smi | sed -E -n 's/.*CUDA Version: ([0-9]+\.[0-9]+).*/\1/p' | head -1)
echo "Driver major: ${DRIVER_MAJOR}   Max CUDA supported by driver: ${CUDA_MAX}"

echo "=== 2. Docker (+ jq, git) ==="
command -v jq >/dev/null 2>&1 && command -v git >/dev/null 2>&1 || { sudo apt-get update -y && sudo apt-get install -y jq git; }
if ! command -v docker >/dev/null 2>&1; then
  sudo apt-get update -y
  sudo apt-get install -y docker.io
  sudo systemctl enable --now docker
fi
sudo usermod -aG docker "$USER" || true
docker --version

echo "=== 3. NVIDIA Container Toolkit ==="
if ! command -v nvidia-ctk >/dev/null 2>&1; then
  curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey \
    | sudo gpg --yes --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
  curl -fsSL https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list \
    | sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' \
    | sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list >/dev/null
  sudo apt-get update -y
  sudo apt-get install -y nvidia-container-toolkit
fi
nvidia-ctk --version
sudo nvidia-ctk runtime configure --runtime=docker >/dev/null
sudo systemctl restart docker

echo "=== 4. Smoke test: GPU visible inside a container ==="
sudo docker run --rm --gpus all ubuntu:22.04 nvidia-smi -L

echo "=== 5. Suggested NGC PyTorch image ==="
CC=$(nvidia-smi --query-gpu=compute_cap --format=csv,noheader | head -1)
echo "GPU compute capability: ${CC}"
cat <<EOF
Rule: pick an NGC tag whose CUDA version <= the driver's max CUDA (${CUDA_MAX}).
  - Safe default used by the labs (CUDA 12.8, needs driver >= 570):  nvcr.io/nvidia/pytorch:25.01-py3
  - Driver >= 580 (CUDA 13.x) on Ampere/Ada/Hopper/Blackwell: newer 26.xx-py3 tags also work
  - Turing (T4, compute 7.5): stay on 25.xx or older tags
Export it for the labs, e.g.:
  echo 'export NGC_PYTORCH=nvcr.io/nvidia/pytorch:25.01-py3' >> ~/.bashrc && source ~/.bashrc

NOTE: log out and back in (or run 'newgrp docker') to use docker without sudo.
EOF
