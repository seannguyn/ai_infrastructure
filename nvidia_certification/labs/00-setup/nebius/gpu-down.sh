#!/usr/bin/env bash
# Delete a Nebius lab VM and its boot disk (by name). Pass -y to skip the prompt.
set -euo pipefail
NAME="${NAME:-nvidia-lab}"
DISK_NAME="${NAME}-boot"

VM_ID=$(nebius compute instance get-by-name --name "$NAME" --format jsonpath='{.metadata.id}' 2>/dev/null || true)
DISK_ID=$(nebius compute disk get-by-name --name "$DISK_NAME" --format jsonpath='{.metadata.id}' 2>/dev/null || true)

echo "VM   ${NAME}: ${VM_ID:-<not found>}"
echo "Disk ${DISK_NAME}: ${DISK_ID:-<not found>}"
[[ -z "$VM_ID" && -z "$DISK_ID" ]] && { echo "Nothing to delete."; exit 0; }

if [[ "${1:-}" != "-y" ]]; then
  read -r -p "Type 'yes' to DELETE these: " ANSWER
  [[ "$ANSWER" == "yes" ]] || { echo "Aborted."; exit 1; }
fi

if [[ -n "$VM_ID" ]]; then
  echo "==> Deleting VM ${VM_ID} ..."
  nebius compute instance delete --id "$VM_ID"
fi

if [[ -n "$DISK_ID" ]]; then
  echo "==> Deleting disk ${DISK_ID} ..."
  # Disk can only be deleted once detached; retry for a short while after VM deletion.
  for _ in $(seq 1 12); do
    if nebius compute disk delete "$DISK_ID" 2>/dev/null; then DISK_ID=""; break; fi
    sleep 10
  done
  [[ -z "$DISK_ID" ]] || echo "⚠️  Disk not deleted yet. Retry: nebius compute disk delete <disk-id>  (check deletion protection)"
fi

echo "==> Remaining instances and disks:"
nebius compute instance list --format json | jq -r '.items[]? | "VM   \(.metadata.name)  \(.metadata.id)"'
nebius compute disk list --format json | jq -r '.items[]? | "DISK \(.metadata.name)  \(.metadata.id)"'
