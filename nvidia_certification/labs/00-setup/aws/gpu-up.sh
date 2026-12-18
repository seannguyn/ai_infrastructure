#!/usr/bin/env bash
# Launch one GPU EC2 instance for an NVIDIA cert lab.
# - Uses the AWS Deep Learning Base OSS NVIDIA Driver GPU AMI (Ubuntu 22.04): driver, CUDA, Docker, NVIDIA Container Toolkit preinstalled
# - SSH allowed from your current public IP only
# - Auto-terminates after MAX_HOURS (instance-initiated shutdown => terminate; root disk is deleted)
# Works with macOS bash 3.2.
set -euo pipefail

INSTANCE_TYPE="${INSTANCE_TYPE:-g6.xlarge}"
REGION="${AWS_REGION:-$(aws configure get region || true)}"
REGION="${REGION:-us-east-1}"
MAX_HOURS="${MAX_HOURS:-3}"
DISK_GB="${DISK_GB:-150}"
USE_SPOT="${USE_SPOT:-false}"
PROJECT_TAG="nvidia-cert-lab"
KEY_NAME="nvidia-lab-${REGION}"
KEY_FILE="${HOME}/.ssh/${KEY_NAME}.pem"
SG_NAME="nvidia-lab-ssh"
SSM_PARAM="/aws/service/deeplearning/ami/x86_64/base-oss-nvidia-driver-gpu-ubuntu-22.04/latest/ami-id"

echo "==> Region: ${REGION} | Type: ${INSTANCE_TYPE} | Spot: ${USE_SPOT} | Auto-terminate: ${MAX_HOURS}h"

# 1. AMI
AMI_ID=$(aws ssm get-parameter --region "$REGION" --name "$SSM_PARAM" --query 'Parameter.Value' --output text)
ROOT_DEV=$(aws ec2 describe-images --region "$REGION" --image-ids "$AMI_ID" --query 'Images[0].RootDeviceName' --output text)
echo "==> AMI: ${AMI_ID} (root device ${ROOT_DEV})"

# 2. SSH key pair (regional)
if ! aws ec2 describe-key-pairs --region "$REGION" --key-names "$KEY_NAME" >/dev/null 2>&1; then
  echo "==> Creating key pair ${KEY_NAME} -> ${KEY_FILE}"
  mkdir -p "${HOME}/.ssh"
  aws ec2 create-key-pair --region "$REGION" --key-name "$KEY_NAME" --key-type ed25519 \
    --query 'KeyMaterial' --output text > "$KEY_FILE"
  chmod 600 "$KEY_FILE"
elif [[ ! -f "$KEY_FILE" ]]; then
  echo "ERROR: key pair ${KEY_NAME} exists in AWS but ${KEY_FILE} is missing locally." >&2
  echo "       Delete it (aws ec2 delete-key-pair --key-name ${KEY_NAME} --region ${REGION}) and rerun." >&2
  exit 1
fi

# 3. Security group in the default VPC, SSH from my IP only
VPC_ID=$(aws ec2 describe-vpcs --region "$REGION" --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text)
if [[ "$VPC_ID" == "None" || -z "$VPC_ID" ]]; then
  echo "ERROR: no default VPC in ${REGION}. Create one (aws ec2 create-default-vpc) or adapt this script." >&2
  exit 1
fi
SG_ID=$(aws ec2 describe-security-groups --region "$REGION" \
  --filters Name=group-name,Values="$SG_NAME" Name=vpc-id,Values="$VPC_ID" \
  --query 'SecurityGroups[0].GroupId' --output text)
if [[ "$SG_ID" == "None" || -z "$SG_ID" ]]; then
  SG_ID=$(aws ec2 create-security-group --region "$REGION" --group-name "$SG_NAME" \
    --description "SSH for NVIDIA cert labs" --vpc-id "$VPC_ID" --query 'GroupId' --output text)
  echo "==> Created security group ${SG_ID}"
fi
MY_IP="$(curl -fsS https://checkip.amazonaws.com | tr -d '[:space:]')/32"
aws ec2 authorize-security-group-ingress --region "$REGION" --group-id "$SG_ID" \
  --protocol tcp --port 22 --cidr "$MY_IP" >/dev/null 2>&1 || true
echo "==> SSH allowed from ${MY_IP}"

# 4. User data: dead-man's switch
USER_DATA="#!/bin/bash
shutdown -h +$(( MAX_HOURS * 60 )) 'NVIDIA lab auto-terminate timer'
"

MARKET_OPTS=()
if [[ "$USE_SPOT" == "true" ]]; then
  MARKET_OPTS=(--instance-market-options 'MarketType=spot,SpotOptions={SpotInstanceType=one-time,InstanceInterruptionBehavior=terminate}')
fi

# 5. Launch
INSTANCE_ID=$(aws ec2 run-instances --region "$REGION" \
  --image-id "$AMI_ID" \
  --instance-type "$INSTANCE_TYPE" \
  --key-name "$KEY_NAME" \
  --security-group-ids "$SG_ID" \
  --block-device-mappings "[{\"DeviceName\":\"${ROOT_DEV}\",\"Ebs\":{\"VolumeSize\":${DISK_GB},\"VolumeType\":\"gp3\",\"DeleteOnTermination\":true}}]" \
  --instance-initiated-shutdown-behavior terminate \
  --user-data "$USER_DATA" \
  --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=${PROJECT_TAG}-${INSTANCE_TYPE}},{Key=Project,Value=${PROJECT_TAG}}]" \
                       "ResourceType=volume,Tags=[{Key=Project,Value=${PROJECT_TAG}}]" \
  ${MARKET_OPTS[@]+"${MARKET_OPTS[@]}"} \
  --query 'Instances[0].InstanceId' --output text)
echo "==> Launched ${INSTANCE_ID}; waiting for running state..."
aws ec2 wait instance-running --region "$REGION" --instance-ids "$INSTANCE_ID"

PUBLIC_IP=$(aws ec2 describe-instances --region "$REGION" --instance-ids "$INSTANCE_ID" \
  --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)

cat <<EOF

✅ Instance ready: ${INSTANCE_ID} (${INSTANCE_TYPE}) at ${PUBLIC_IP}
   Auto-terminates in ${MAX_HOURS}h (disk is deleted then).

   Copy lab scripts:  scp -i ${KEY_FILE} -r "$(cd "$(dirname "$0")/../.." && pwd)/scripts" ubuntu@${PUBLIC_IP}:~/
   Connect:           ssh -i ${KEY_FILE} ubuntu@${PUBLIC_IP}
   (SSH may take ~1 min after boot. Accept the host key on first connect.)

   When done:         ./gpu-down.sh
EOF
