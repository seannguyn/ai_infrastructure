# Lab 07: Multi-GPU Communication: NCCL, PCIe vs NVLink

> **Exam link:** NCA-AIIO 2.2 (scaling), 2.7–2.9 (networking) · **Fundamentals:** [05 Networking](../00-fundamentals/05-networking-for-ai.md#7-parallelism--why-the-network-matters), [03 Platforms](../00-fundamentals/03-nvidia-hardware-platforms.md)
> **Where:** Part A on AWS `g4dn.12xlarge` (4× T4, PCIe only) · Part B on Nebius 8× H100 (NVLink/NVSwitch) · **Time:** ~1–1.5 h · **Cost:** ~$5 (A) + ~$25 (B)

## Goal
Measure the single most important number for distributed training inside a server: **all-reduce bandwidth**. Compare a PCIe-only box with an NVSwitch box (HGX H100), and learn to read `nvidia-smi topo -m` and NCCL's debug output.

> [!WARNING]
> **Quota and cost check before you start.** `g4dn.12xlarge` needs 48 vCPUs of G/VT quota. Nebius 8× H100 costs ~$36 per hour. Have everything ready, finish in ~40 minutes, and set a phone timer.

## Background: what you're measuring
- **All-reduce** = every GPU ends up with the sum of every GPU's data. It's how data-parallel training averages gradients every step.
- `nccl-tests` reports two bandwidths:
  - **algbw** = data size ÷ time.
  - **busbw** = algbw × 2(n−1)/n for all-reduce. It's normalised so you can compare it with the hardware link speed, whatever the GPU count. **Quote busbw.**

## Part A: PCIe-only (AWS g4dn.12xlarge)
```bash
INSTANCE_TYPE=g4dn.12xlarge MAX_HOURS=2 USE_SPOT=true ./gpu-up.sh      # labs/00-setup/aws
```
On the VM:
```bash
bash ~/scripts/vm-bootstrap.sh
export NGC_PYTORCH=nvcr.io/nvidia/pytorch:24.12-py3     # T4/Turing: use a 25.xx-or-older tag
nvidia-smi topo -m          # expect PHB / NODE / SYS between GPUs: no NV#
nvidia-smi topo -p2p r      # can GPUs read each other's memory directly over PCIe?
nvidia-smi nvlink -s        # no NVLink on T4
```
Build and run nccl-tests inside the NGC container (it already has CUDA + NCCL):
```bash
docker run --rm -it --gpus all --ipc=host --ulimit memlock=-1 -v ~/scripts:/s $NGC_PYTORCH bash
# --- inside the container ---
git clone --depth 1 https://github.com/NVIDIA/nccl-tests.git /tmp/nccl-tests && cd /tmp/nccl-tests
make -j"$(nproc)" > /dev/null && ls build/
./build/all_reduce_perf -b 8 -e 1G -f 2 -g 4                     # 4 GPUs, 8 B .. 1 GB
NCCL_DEBUG=INFO ./build/all_reduce_perf -b 1G -e 1G -g 4 2>&1 | grep -E "via|Channel|Ring|Tree" | head -20
NCCL_P2P_DISABLE=1 ./build/all_reduce_perf -b 8 -e 1G -f 2 -g 4  # force traffic through host memory
./build/all_gather_perf -b 8 -e 1G -f 2 -g 4
```

Record:

| Test | Peak busbw (GB/s) | Message size at peak | Transport (from NCCL_DEBUG) |
|---|---|---|---|
| all_reduce, 4× T4 | | | P2P or SHM? |
| all_reduce, P2P disabled | | | SHM |
| all_gather | | | |

**Teardown Part A now:** `exit` the container and VM, then `./gpu-down.sh`.

## Part B: NVLink/NVSwitch (Nebius 8× H100)
```bash
cd labs/00-setup/nebius
PRESET=8gpu-128vcpu-1600gb ./gpu-up.sh              # set a phone timer NOW
scp -r ../../scripts labuser@<ip>:~/scripts && ssh labuser@<ip>
```
On the VM:
```bash
bash ~/scripts/vm-bootstrap.sh
export NGC_PYTORCH=nvcr.io/nvidia/pytorch:25.01-py3
nvidia-smi topo -m          # expect NV18 between every pair: 18 NVLink4 links via NVSwitch
nvidia-smi nvlink -s -i 0   # per-link speed (~26.5 GB/s per link per direction on H100)
nvidia-smi -q | grep -i -A2 fabric    # Fabric Manager state (needed for NVSwitch systems)
```
Then run the same container steps with `-g 8`, and also `-g 2` and `-g 4`:
```bash
./build/all_reduce_perf -b 8 -e 8G -f 2 -g 8
NCCL_DEBUG=INFO ./build/all_reduce_perf -b 8G -e 8G -g 8 2>&1 | grep -E "via|NVLS|Channel" | head -20
NCCL_NVLS_ENABLE=0 ./build/all_reduce_perf -b 8 -e 8G -f 2 -g 8    # turn off NVLink SHARP (in-switch reduction)
```

| Test | Peak busbw (GB/s) | Notes |
|---|---|---|
| all_reduce, 8× H100 | | expect several hundred GB/s |
| all_reduce, NVLS off | | does in-switch reduction (NVLink SHARP) help? |
| all_reduce, 2 GPUs | | |

**Teardown Part B immediately:** `exit`, then `./gpu-down.sh` in `labs/00-setup/nebius`.

## What this teaches
> [!IMPORTANT]
> - **PCIe** all-reduce on T4s: a few to ~10 GB/s busbw. **NVSwitch** H100: hundreds of GB/s, so the difference is **~50×**. That's why HGX/DGX boards exist, and why tensor parallelism (which all-reduces *every layer*) is kept **inside** an NVLink domain.
> - `topo -m` legend:
>   - `NV#`: # NVLink connections.
>   - `PIX`: same PCIe switch.
>   - `PXB`: multiple PCIe switches.
>   - `PHB`: through the CPU's PCIe host bridge.
>   - `NODE`: across PCIe host bridges within one NUMA node.
>   - `SYS`: across the inter-CPU link (QPI/UPI).
>
>   Further down that list = slower.
> - Small messages are **latency-bound** (low busbw); large messages reach peak bandwidth. Gradient bucketing in DDP exists to send bigger messages.
> - Between servers, NCCL uses **InfiniBand/RoCE with GPUDirect RDMA** (`NET/IB` in the debug output). One 400 Gb/s NIC ≈ 50 GB/s, which is why HGX nodes have **8 compute NICs** (one per GPU). That's the pro-level NCP-AIN/AII topic: rails, fat-tree, SHARP.
> - **NVL72** extends the NVLink domain to 72 GPUs in one rack, so tensor- and expert-parallel traffic stays on NVLink across the rack.

## Challenge questions
1. Why is busbw, not algbw, the number to compare with link speed?
2. Your 8-GPU all-reduce reached 1/10th of the expected busbw. List three things to check.
3. Why do large-model training frameworks put tensor parallelism inside a node and data parallelism across nodes?
4. What does Fabric Manager do on an HGX H100 system, and what happens to multi-GPU jobs if it isn't running?

<details><summary>Answers</summary>

1. busbw corrects for the algorithm's traffic pattern (2(n−1)/n for ring all-reduce), so it reflects the actual per-link load and is comparable across GPU counts.
2. Check `topo -m` (is NVLink actually present?), Fabric Manager status, `NCCL_DEBUG=INFO` transports (P2P/NVLS vs SHM), environment overrides (e.g. P2P disabled), PCIe ACS/IOMMU settings in VMs, GPU clocks/thermals, and that the GPU count/affinity is right.
3. TP exchanges activations every layer (huge, latency-sensitive traffic), so it needs NVLink. DP all-reduces gradients once per step and can overlap with compute, so it tolerates the slower scale-out network.
4. It configures the NVSwitch fabric (routing between GPUs). Without it, NVLink peer access across the switches doesn't come up: CUDA init can fail or GPUs show as unavailable for multi-GPU jobs.
</details>

## Lab notes
*Both `topo -m` outputs side by side, and your busbw tables.*
