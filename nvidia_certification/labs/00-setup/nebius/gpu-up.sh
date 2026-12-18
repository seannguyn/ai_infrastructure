#!/usr/bin/env bash
# Create a Nebius GPU VM for an NVIDIA cert lab.
# Requires: nebius CLI (profile configured), jq, an SSH public key.
# Based on docs.nebius.com (compute/storage/manage, compute/virtual-machines/manage, /connect), Dec 2026.
set -euo pipefail

NAME="${NAME:-nvidia-lab}"
PLATFORM="${PLATFORM:-gpu-h100-sxm}"
PRESET="${PRESET:-1gpu-16vcpu-200gb}"
IMAGE_FAMILY="${IMAGE_FAMILY:-ubuntu24.04-cuda13.0}"
DISK_GB="${DISK_GB:-200}"
SSH_PUB="${SSH_PUB:-$HOME/.ssh/id_ed25519.pub}"
VM_USER="${VM_USER:-labuser}"

command -v nebius >/dev/null || { echo "nebius CLI not found (brew install --cask nebius)"; exit 1; }
command -v jq >/dev/null || { echo "jq not found (brew install jq)"; exit 1; }
[[ -f "$SSH_PUB" ]] || { echo "SSH public key ${SSH_PUB} not found (ssh-keygen -t ed25519)"; exit 1; }

echo "==> ${NAME}: ${PLATFORM} / ${PRESET} / ${IMAGE_FAMILY} / ${DISK_GB} GiB"

SUBNET_ID=$(nebius vpc subnet list --format jsonpath='{.items[0].metadata.id}')
[[ -n "$SUBNET_ID" ]] || { echo "No subnet found in this project."; exit 1; }
echo "==> Subnet: ${SUBNET_ID}"

USER_DATA="#cloud-config
users:
  - name: ${VM_USER}
    sudo: ALL=(ALL) NOPASSWD:ALL
    shell: /bin/bash
    ssh_authorized_keys:
      - $(cat "$SSH_PUB")
"

echo "==> Creating boot disk ${NAME}-boot ..."
BOOT_DISK_ID=$(nebius compute disk create \
  --name "${NAME}-boot" \
  --size-gibibytes "$DISK_GB" \
  --type network_ssd \
  --source-image-family-image-family "$IMAGE_FAMILY" \
  --block-size-bytes 4096 \
  --format jsonpath='{.metadata.id}')
echo "==> Disk: ${BOOT_DISK_ID}"

echo "==> Creating VM ${NAME} ..."
nebius compute instance create \
  --name "$NAME" \
  --resources-platform "$PLATFORM" \
  --resources-preset "$PRESET" \
  --boot-disk-existing-disk-id "$BOOT_DISK_ID" \
  --boot-disk-attach-mode READ_WRITE \
  --cloud-init-user-data "$USER_DATA" \
  --network-interfaces "[{\"name\":\"eth0\",\"ip_address\":{},\"public_ip_address\":{},\"subnet_id\":\"${SUBNET_ID}\"}]" \
  >/dev/null

echo "==> Waiting for public IP ..."
PUBLIC_IP=""
for _ in $(seq 1 30); do
  PUBLIC_IP=$(nebius compute instance get-by-name --name "$NAME" --format json \
    | jq -r '.status.network_interfaces[0].public_ip_address.address // empty | split("/")[0]')
  [[ -n "$PUBLIC_IP" ]] && break
  sleep 10
done
[[ -n "$PUBLIC_IP" ]] || { echo "Timed out waiting for IP. Check: nebius compute instance get-by-name --name ${NAME}"; exit 1; }

LAB_SCRIPTS="$(cd "$(dirname "$0")/../.." && pwd)/scripts"
cat <<EOF

✅ VM ${NAME} is up at ${PUBLIC_IP}  (${PLATFORM}, ${PRESET})
   ⏱  Billing is running: set a timer now!

   Copy lab scripts:  scp -r "${LAB_SCRIPTS}" ${VM_USER}@${PUBLIC_IP}:~/
   Connect:           ssh ${VM_USER}@${PUBLIC_IP}
   (cloud-init may need 1–3 min before SSH works)

   When done:         NAME=${NAME} ./gpu-down.sh
EOF
