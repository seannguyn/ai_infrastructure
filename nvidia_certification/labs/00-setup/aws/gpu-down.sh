#!/usr/bin/env bash
# Terminate ALL instances tagged Project=nvidia-cert-lab in the region (after confirmation).
# Pass -y to skip the prompt.
set -euo pipefail
REGION="${AWS_REGION:-$(aws configure get region || true)}"
REGION="${REGION:-us-east-1}"

IDS=$(aws ec2 describe-instances --region "$REGION" \
  --filters Name=tag:Project,Values=nvidia-cert-lab \
            Name=instance-state-name,Values=pending,running,stopping,stopped \
  --query 'Reservations[].Instances[].InstanceId' --output text)

if [[ -z "$IDS" ]]; then
  echo "No lab instances alive in ${REGION}. Nothing to do."
  exit 0
fi

echo "Will TERMINATE in ${REGION}: ${IDS}"
echo "(Root disks are deleted on termination. Copy out anything you need first.)"
if [[ "${1:-}" != "-y" ]]; then
  read -r -p "Type 'yes' to continue: " ANSWER
  [[ "$ANSWER" == "yes" ]] || { echo "Aborted."; exit 1; }
fi

# shellcheck disable=SC2086
aws ec2 terminate-instances --region "$REGION" --instance-ids $IDS --query 'TerminatingInstances[].[InstanceId,CurrentState.Name]' --output text
# shellcheck disable=SC2086
aws ec2 wait instance-terminated --region "$REGION" --instance-ids $IDS
echo "✅ Terminated. Run ./gpu-status.sh to double-check."
