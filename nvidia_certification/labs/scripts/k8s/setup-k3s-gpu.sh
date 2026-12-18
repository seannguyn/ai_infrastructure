#!/usr/bin/env bash
# k3s + NVIDIA GPU Operator on one GPU VM (Lab 05).
# Prereqs: NVIDIA driver + nvidia-container-toolkit already on the host (run ../vm-bootstrap.sh first).
set -euo pipefail
cd "$(dirname "$0")"
GPU_OPERATOR_VERSION="${GPU_OPERATOR_VERSION:-v26.7.3}"   # check docs.nvidia.com for the current release

echo "=== 1. k3s (with nvidia as the default container runtime) ==="
sudo mkdir -p /etc/rancher/k3s
sudo cp k3s-config.yaml /etc/rancher/k3s/config.yaml
curl -sfL https://get.k3s.io | sh -
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
grep -q 'KUBECONFIG=/etc/rancher/k3s/k3s.yaml' ~/.bashrc || echo 'export KUBECONFIG=/etc/rancher/k3s/k3s.yaml' >> ~/.bashrc
kubectl wait --for=condition=Ready node --all --timeout=120s
echo "-- nvidia runtime detected by k3s?"
sudo grep -n nvidia /var/lib/rancher/k3s/agent/etc/containerd/config.toml | head -5 || echo "!! not found: is nvidia-container-toolkit installed?"
kubectl get runtimeclass

echo "=== 2. Helm ==="
command -v helm >/dev/null || curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

echo "=== 3. GPU Operator (host already has driver + toolkit) ==="
helm repo add nvidia https://helm.ngc.nvidia.com/nvidia >/dev/null 2>&1 || true
helm repo update
helm install --wait --timeout 10m gpu-operator -n gpu-operator --create-namespace nvidia/gpu-operator \
  --version="${GPU_OPERATOR_VERSION}" \
  --set driver.enabled=false \
  --set toolkit.enabled=false
kubectl get pods -n gpu-operator
echo
echo "-- GPUs the node advertises:"
kubectl get node -o jsonpath='{.items[0].status.allocatable.nvidia\.com/gpu}{"\n"}'
