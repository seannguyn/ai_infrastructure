# Lab 08: MIG (Multi-Instance GPU) and GPU Sharing

> **Exam link:** NCA-AIIO 3.4 (virtualization) · **Notes:** [AIIO 3.4 Virtualization](../nca-aiio/03-ai-operations/04-virtualization.md)
> **Where:** Nebius 1× H100 (`gpu-h100-sxm`, `1gpu-16vcpu-200gb`). Fallback: AWS `p4d.24xlarge`/`p5` (expensive) · **Time:** ~1 h · **Cost:** ~$5

## Goal
Split one H100 into hardware-isolated GPU instances, run workloads in them at the same time, and see the difference between **MIG isolation** and **time-slicing** (Lab 05).

> [!NOTE]
> MIG mode on a cloud VM depends on the provider allowing a GPU reset inside the VM. This lab tells you to **try it**: if `nvidia-smi -mig 1` is refused, record the message (that's a real-world lesson too), switch to the fallback, or do the paper version in [step 7](#7-paper-version-if-mig-is-unavailable).

## 1. Launch
```bash
cd labs/00-setup/nebius && ./gpu-up.sh          # default: 1× H100. Set a phone timer
scp -r ../../scripts labuser@<ip>:~/scripts && ssh labuser@<ip>
bash ~/scripts/vm-bootstrap.sh && export NGC_PYTORCH=nvcr.io/nvidia/pytorch:25.01-py3
```

## 2. Enable MIG mode
```bash
nvidia-smi -i 0 --query-gpu=name,mig.mode.current,mig.mode.pending --format=csv
sudo systemctl stop nvidia-dcgm 2>/dev/null || true      # nothing may hold the GPU open
sudo nvidia-smi -i 0 -mig 1
nvidia-smi -i 0 --query-gpu=mig.mode.current --format=csv
```
If it says a reset is pending, run `sudo nvidia-smi -i 0 -r` (GPU reset; nothing may be using the GPU). If that's refused in the VM, MIG isn't available here, so go to step 7.

## 3. Explore the profiles
```bash
sudo nvidia-smi mig -lgip         # GPU instance profiles: name, ID, free/total, memory, SMs
sudo nvidia-smi mig -lgipp        # valid placements (which slice positions each profile can use)
```
H100 80 GB profiles: `1g.10gb` (×7), `1g.20gb` (×4), `2g.20gb` (×3), `3g.40gb` (×2), `4g.40gb` (×1), `7g.80gb` (×1).
**Read the name:** `3g.40gb` = 3 compute slices (of 7) + 40 GB memory (of 80, in 10 GB units; there are 8 memory slices).

## 4. Create instances
```bash
# Two half-GPUs: GPU instances (-cgi) + their default compute instances (-C)
sudo nvidia-smi mig -i 0 -cgi 3g.40gb,3g.40gb -C
nvidia-smi -L                      # note the MIG-xxxxxxxx UUIDs
sudo nvidia-smi mig -lgi; sudo nvidia-smi mig -lci
nvidia-smi                         # MIG devices table at the bottom
```
Run one benchmark in **each** instance at the same time:
```bash
MIG1=$(nvidia-smi -L | grep -o 'MIG-[^)]*' | sed -n 1p)
MIG2=$(nvidia-smi -L | grep -o 'MIG-[^)]*' | sed -n 2p)
docker run --rm --gpus "\"device=$MIG1\"" -v ~/scripts:/s $NGC_PYTORCH python /s/matmul_bench.py --duration 30 &
docker run --rm --gpus "\"device=$MIG2\"" -v ~/scripts:/s $NGC_PYTORCH python /s/matmul_bench.py --duration 30 &
wait
```
Then run one alone, then the full GPU for comparison (after step 6 cleanup, or on a second VM):

| Run | TFLOPS each | Memory visible to the container |
|---|---|---|
| 3g.40gb alone | | |
| 3g.40gb ×2 at the same time | | |
| Full GPU (MIG off) | | |

**Expected:** each 3g instance delivers about 3/7 of the full GPU, *whether or not the other is busy*. That's **QoS isolation**. Inside the container, `nvidia-smi` shows only ~40 GB.

## 5. Seven small instances (inference-style packing)
```bash
sudo nvidia-smi mig -i 0 -dci && sudo nvidia-smi mig -i 0 -dgi       # destroy compute, then GPU instances
sudo nvidia-smi mig -i 0 -cgi 1g.10gb,1g.10gb,1g.10gb,1g.10gb,1g.10gb,1g.10gb,1g.10gb -C
nvidia-smi -L | grep MIG | wc -l                                      # 7
```
> [!NOTE]
> **What this teaches:** one H100 can serve **7 isolated small models or users**, each with guaranteed memory, cache and SMs, and with **fault isolation** (a crash in one instance doesn't touch the others). Under Kubernetes the GPU Operator exposes them as `nvidia.com/mig-1g.10gb` (mixed strategy) or as plain `nvidia.com/gpu` (single strategy).

## 6. Clean up MIG (always do this before teardown)
```bash
sudo nvidia-smi mig -i 0 -dci
sudo nvidia-smi mig -i 0 -dgi
sudo nvidia-smi -i 0 -mig 0
nvidia-smi -i 0 --query-gpu=mig.mode.current --format=csv
```

## 7. Paper version (if MIG is unavailable)
Answer these using the profile list in step 3:
1. Which combinations fit on one H100 80 GB: (a) `4g.40gb + 3g.40gb`, (b) `3g.40gb ×2 + 1g.10gb`, (c) `2g.20gb ×3 + 1g.10gb`?
2. A team needs 5 isolated inference endpoints of ≤ 9 GB each, plus one 35 GB fine-tuning job. Design the layout.

<details><summary>Answers</summary>

1. (a) Yes: 4 + 3 = 7 compute slices, 4 + 4 = 8 memory slices. (b) No: 3 + 3 + 1 = 7 compute slices fits, but the memory needs 4 + 4 + 1 = 9 of 8 slices. (c) Yes: 2 + 2 + 2 + 1 = 7 compute and 2 + 2 + 2 + 1 = 7 memory slices.
2. The best single-GPU layout is one `3g.40gb` (the 35 GB job) + four `1g.10gb`. That uses 3 + 4 = 7 compute slices and 4 + 4 = 8 memory slices, so the GPU is full with only **4** endpoints. (`4g.40gb` for the job leaves room for just 3.) The fifth endpoint needs a second GPU, or two endpoints must share one instance and lose isolation from each other. The lesson: **MIG layouts are a packing problem with fixed shapes**, and capacity planning has to account for that.
</details>

## Sharing options compared (exam lens)
| Method | Isolation | Where configured | Typical use |
|---|---|---|---|
| **Passthrough** | Whole GPU to one VM | Hypervisor | Max performance in a VM |
| **vGPU** | Time-sliced (or MIG-backed) VMs with memory limits | Hypervisor + NVIDIA vGPU software (licensed) | VDI, VMware/KVM shared GPUs |
| **MIG** | Hardware: SMs, L2, memory, bandwidth | `nvidia-smi mig` / GPU Operator | Multi-tenant inference, guaranteed QoS |
| **Time-slicing** | None (shared memory, context switching) | Device plugin config | Dev/test, light jobs |
| **MPS** | Processes share the GPU at the same time; optional limits | MPS control daemon | Many small cooperative CUDA processes (HPC) |

## Challenge questions
1. What is the difference between a GPU instance (GI) and a compute instance (CI)?
2. Why does MIG give predictable latency while time-slicing doesn't?
3. Can you change MIG layouts while jobs are running on other instances?
4. Your customer has T4 and L4 GPUs and wants MIG. What do you tell them?

<details><summary>Answers</summary>

1. A GI owns a slice of memory, L2 cache and SMs (the isolation boundary). A CI subdivides a GI's SMs into compute partitions that share that GI's memory.
2. Each MIG instance has dedicated SMs, memory bandwidth and cache, so neighbours can't steal them. Time-slicing shares everything and switches contexts, so performance depends on who else is running.
3. You can create or destroy instances in free space without touching running instances. But enabling or disabling MIG mode needs the whole GPU idle (and a reset).
4. MIG needs A30/A100/H100/H200/B200-class data-center GPUs. On T4/L4, use time-slicing, MPS or vGPU instead.
</details>

## Teardown
```bash
exit
cd labs/00-setup/nebius && ./gpu-down.sh
```

## Lab notes
*Did MIG work on your VM? Write down your profile list and the isolation results.*
