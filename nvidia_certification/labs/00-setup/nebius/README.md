# Lab 00 · Nebius AI Cloud Setup

Nebius is an AI-native cloud with **H100/H200/B200/B300 SXM GPUs (NVLink/NVSwitch)**, InfiniBand GPU clusters, Managed Kubernetes and Managed Slurm (Soperator). Use it for the labs that need **real data center GPUs**: NVLink topology, MIG, H100 power behaviour.

> [!IMPORTANT]
> Commands below follow the Nebius docs (docs.nebius.com) as read on 2026-12-18. If a flag is rejected, check `nebius compute instance create --help` and the docs, because the CLI evolves.

## 1. Install the CLI and create a profile (on your Mac)
```bash
brew install --cask nebius
```
```bash
nebius version
```
```bash
brew install jq
```
Create a profile. The browser login happens interactively. Find your **project ID** in the console (Project settings), then:
```bash
nebius profile create --profile lab --endpoint api.nebius.cloud --federation-endpoint auth.nebius.com --parent-id <your-project-id>
```
```bash
nebius profile list
```
Optional shell completion:
```bash
echo 'source <(nebius completion zsh)' >> ~/.zshrc
```

## 2. Know the regions and GPU platforms
| Platform ID | GPU | 1-GPU preset | 8-GPU preset | Region(s) (Dec 2026) |
|---|---|---|---|---|
| `gpu-h100-sxm` | H100 NVLink | `1gpu-16vcpu-200gb` | `8gpu-128vcpu-1600gb` | eu-north1 |
| `gpu-h200-sxm` | H200 NVLink | `1gpu-16vcpu-200gb` | `8gpu-128vcpu-1600gb` | eu-north1, eu-north2, eu-west1, us-central1 |
| `gpu-b200-sxm` | B200 NVLink | `1gpu-20vcpu-224gb` | `8gpu-160vcpu-1792gb` | us-central1 |
| `gpu-l40s-a` | L40S (PCIe) | `1gpu-8vcpu-32gb` | — | eu-north1 |

List the platforms available to your project:
```bash
nebius compute platform list
```
List public images (look for `ubuntu24.04-cuda13.0`, the recommended GPU image):
```bash
nebius compute image list-public --region eu-north1
```

**Approximate list prices** (per GPU-hour, on demand): H100 ~$4.50, H200 ~$5.40, B200 ~$8.50, L40S from ~$1.55. Preemptible starts lower. See https://nebius.com/prices.
An 8× H100 VM is therefore **about $36/h**, so plan the lab and keep it under 45 minutes.

> [!NOTE]
> Your project needs **GPU quota** for the platform and region. Check it in the console (Quotas). New accounts may need to request it.

## 3. Networking
The scripts use your project's first subnet:
```bash
nebius vpc subnet list --format jsonpath='{.items[0].metadata.id}'
```

## 4. The scripts
| Script | What it does |
|---|---|
| [`gpu-up.sh`](gpu-up.sh) | Creates a boot disk from `ubuntu24.04-cuda13.0`, then a VM with a public IP and your SSH key via cloud-init. Prints the SSH command |
| [`gpu-down.sh`](gpu-down.sh) | Deletes the VM **and** its boot disk (by name), after confirmation |

```bash
cd labs/00-setup/nebius
chmod +x *.sh
```
```bash
./gpu-up.sh                                          # 1× H100
```
```bash
PRESET=8gpu-128vcpu-1600gb NAME=lab-8xh100 ./gpu-up.sh   # 8× H100 (Lab 07)
```
```bash
NAME=lab-8xh100 ./gpu-down.sh
```
```bash
nebius compute instance list && nebius compute disk list   # verify nothing is left
```

| Variable | Default | Meaning |
|---|---|---|
| `NAME` | `nvidia-lab` | VM name (the disk is `${NAME}-boot`) |
| `PLATFORM` | `gpu-h100-sxm` | Platform ID |
| `PRESET` | `1gpu-16vcpu-200gb` | Resource preset |
| `IMAGE_FAMILY` | `ubuntu24.04-cuda13.0` | Boot image family |
| `DISK_GB` | `200` | Boot disk size |
| `SSH_PUB` | `~/.ssh/id_ed25519.pub` | Public key to install |
| `VM_USER` | `labuser` | Login user (don't use `root` or `admin`) |

If you don't have an SSH key:
```bash
ssh-keygen -t ed25519
```

> [!WARNING]
> **No auto-stop.** Nebius treats `shutdown` from inside the guest as a failure, so the AWS dead-man's-switch trick doesn't apply. **Set a timer** and always run `gpu-down.sh`. A stopped VM's disk may still be billed, which is why the script deletes the disk too.

## 5. Managed Kubernetes (optional, for Lab 05)
Nebius Managed Kubernetes preinstalls NVIDIA drivers and the Container Toolkit on GPU node groups by default. The key commands from the docs are below; see Lab 05 for usage.
```bash
nebius mk8s cluster create --name lab-k8s --control-plane-subnet-id <subnet-id> --control-plane-endpoints-public-endpoint=true
```
```bash
nebius mk8s node-group create --parent-id <cluster-id> --name gpu --fixed-node-count 1 \
  --template-resources-platform gpu-h100-sxm --template-resources-preset 1gpu-16vcpu-200gb \
  --template-gpu-settings-drivers-preset cuda13.0
```
```bash
nebius mk8s cluster get-credentials --id <cluster-id> --external
```
Delete the node group and cluster when done (console, or `nebius mk8s node-group delete` / `nebius mk8s cluster delete`).

## 6. Managed Slurm (Soperator): pro-level, optional
Soperator (Slurm on Kubernetes) is created from the **web console**: AI orchestration → Soperator → Create cluster. It's great for NCP-AIO practice later. It isn't needed for the associate exams.
