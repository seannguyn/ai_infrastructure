#!/usr/bin/env bash
# List all NVIDIA lab instances (any non-terminated state) in the region.
set -euo pipefail
REGION="${AWS_REGION:-$(aws configure get region || true)}"
REGION="${REGION:-us-east-1}"

aws ec2 describe-instances --region "$REGION" \
  --filters Name=tag:Project,Values=nvidia-cert-lab \
            Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down \
  --query 'Reservations[].Instances[].{ID:InstanceId,Type:InstanceType,State:State.Name,IP:PublicIpAddress,Launched:LaunchTime,Lifecycle:InstanceLifecycle}' \
  --output table

COUNT=$(aws ec2 describe-instances --region "$REGION" \
  --filters Name=tag:Project,Values=nvidia-cert-lab \
            Name=instance-state-name,Values=pending,running,stopping,stopped \
  --query 'length(Reservations[].Instances[])' --output text)
echo "Lab instances still alive in ${REGION}: ${COUNT}"
