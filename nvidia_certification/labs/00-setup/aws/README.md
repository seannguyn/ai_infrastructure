# Lab 00 · AWS Setup

One-time preparation (≈30 min). After this, every AWS lab starts with `./gpu-up.sh` and ends with `./gpu-down.sh`.

## 1. Install and configure the AWS CLI (on your Mac)
```bash
brew install awscli
```
```bash
aws configure sso      # recommended (IAM Identity Center), or: aws configure
```
```bash
aws sts get-caller-identity
```
Pick a default region with good GPU capacity. `us-east-1` and `us-west-2` have the widest choice. `ap-southeast-2` (Sydney) is closer to you but has fewer GPU types, so check it:
```bash
aws ec2 describe-instance-type-offerings --location-type region --region ap-southeast-2 \
  --filters Name=instance-type,Values=g4dn.xlarge,g4dn.12xlarge,g5.xlarge,g6.xlarge,g6e.xlarge,p4d.24xlarge,p5.48xlarge \
  --query 'InstanceTypeOfferings[].InstanceType' --output table
```

## 2. Check and raise GPU quotas
New accounts often have a **GPU vCPU quota of 0**. Quotas are counted in **vCPUs**, not instances. g4dn.xlarge = 4 vCPU, g4dn.12xlarge = 48 vCPU.

| Quota | Code |
|---|---|
| Running On-Demand **G and VT** instances | `L-DB2E81BA` |
| All **G and VT Spot** Instance Requests | `L-3819A6DF` |
| Running On-Demand **P** instances | `L-417A185B` |
| All **P Spot** Instance Requests | `L-7212CCBC` |

Check the current value:
```bash
aws service-quotas get-service-quota --service-code ec2 --quota-code L-DB2E81BA --query 'Quota.Value'
```
To request an increase, use the console (Service Quotas → Amazon EC2 → search "G and VT") or the CLI below. Ask for **48** to cover the 4-GPU lab. Approval can take hours to days, so do this first.
```bash
aws service-quotas request-service-quota-increase --service-code ec2 --quota-code L-DB2E81BA --desired-value 48
```

## 3. Set a budget alarm (do not skip)
Console → **Billing and Cost Management → Budgets → Create budget**, then choose the *Monthly cost budget* template. Set it to **$50** (or your limit) and add your email. AWS alerts at 85% and 100% by default; add 50% as well.

## 4. Pick an instance for the lab
| Instance | GPU | GPU memory | vCPU | Approx. on-demand $/h (us-east-1) | Good for |
|---|---|---|---|---|---|
| `g4dn.xlarge` | 1× T4 (Turing) | 16 GB | 4 | ~0.53 | Cheapest, but Turing isn't supported by NGC 26.xx containers, so use 25.xx tags |
| `g6.xlarge` | 1× L4 (Ada) | 24 GB | 4 | ~0.80 | **Default** for labs 01–06 and 09: BF16 + FP8, current NGC support |
| `g5.xlarge` | 1× A10G (Ampere) | 24 GB | 4 | ~1.01 | Lab 03 alternative |
| `g6e.xlarge` | 1× L40S (Ada) | 48 GB | 4 | ~1.86 | Bigger inference models |
| `g4dn.12xlarge` | 4× T4, **PCIe only** | 4×16 GB | 48 | ~3.91 | Lab 07 (PCIe topology; use an NGC 25.xx tag) |
| `p4d.24xlarge` | 8× A100 40 GB, NVSwitch | 320 GB | 96 | ~22 | MIG / NVLink (expensive) |
| `p5.48xlarge` | 8× H100, NVSwitch | 640 GB | 192 | ~55 | Pro-level only |

Prices are approximate and change, so check https://aws.amazon.com/ec2/pricing/on-demand/. Spot is usually far cheaper.

## 5. The scripts
| Script | What it does |
|---|---|
| [`gpu-up.sh`](gpu-up.sh) | Finds the latest **AWS Deep Learning Base OSS NVIDIA Driver GPU AMI (Ubuntu 22.04)** (NVIDIA driver, CUDA, Docker and NVIDIA Container Toolkit preinstalled). Creates an SSH key and a security group limited to **your IP only**. Launches the instance with an **auto-terminate timer**, tags it, and prints the SSH command |
| [`gpu-status.sh`](gpu-status.sh) | Lists all lab instances (any state) in the region |
| [`gpu-down.sh`](gpu-down.sh) | Terminates all lab-tagged instances in the region, after confirmation |

```bash
cd labs/00-setup/aws
chmod +x *.sh
```
```bash
INSTANCE_TYPE=g6.xlarge MAX_HOURS=2 ./gpu-up.sh
```
```bash
USE_SPOT=true INSTANCE_TYPE=g6.xlarge ./gpu-up.sh
```
```bash
./gpu-status.sh
```
```bash
./gpu-down.sh
```

Environment variables for `gpu-up.sh`:

| Variable | Default | Meaning |
|---|---|---|
| `INSTANCE_TYPE` | `g6.xlarge` | EC2 type |
| `AWS_REGION` | your CLI default | Region |
| `MAX_HOURS` | `3` | Auto-terminate after this many hours |
| `DISK_GB` | `150` | Root volume size (NGC containers are large) |
| `USE_SPOT` | `false` | `true` for a Spot instance (cheaper; may be interrupted) |

## 6. First login checklist
After `gpu-up.sh` prints the SSH command:
```bash
scp -i ~/.ssh/nvidia-lab-<region>.pem -r ../../scripts ubuntu@<ip>:~/
```
```bash
ssh -i ~/.ssh/nvidia-lab-<region>.pem ubuntu@<ip>
```
Then, on the VM:
```bash
nvidia-smi
bash ~/scripts/vm-bootstrap.sh     # verifies Docker + NVIDIA Container Toolkit
```

> [!TIP]
> If you get `InsufficientInstanceCapacity`, try another availability zone or region, a different instance type, or Spot. If you get `VcpuLimitExceeded`, your quota (step 2) is too low.
