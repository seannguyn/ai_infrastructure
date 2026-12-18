# Lab 01: GPU First Contact

> **Exam link:** NCA-AIIO 1.8 (GPU vs CPU), 2.1 (hardware requirements) · **Fundamentals:** [02 Compute](../00-fundamentals/02-compute-architecture-cpu-gpu.md), [03 Platforms](../00-fundamentals/03-nvidia-hardware-platforms.md)
> **Where:** AWS `g6.xlarge` (1× L4) · **Time:** ~1 h · **Cost:** ~$1

## Goal
Meet a data center GPU the way an operator does: identify it, read its vital signs, see its topology, and *measure* (not just read about) why GPUs beat CPUs for AI. You'll also find out how much precision and memory bandwidth matter.

## 1. Launch
```bash
cd labs/00-setup/aws
INSTANCE_TYPE=g6.xlarge MAX_HOURS=2 ./gpu-up.sh
# copy the scripts folder up (the launcher prints the exact scp/ssh lines)
scp -i ~/.ssh/nvidia-lab-<region>.pem -r ../../scripts ubuntu@<ip>:~/scripts
ssh -i ~/.ssh/nvidia-lab-<region>.pem ubuntu@<ip>
```
On the VM:
```bash
bash ~/scripts/vm-bootstrap.sh          # checks the driver, Docker and the NVIDIA Container Toolkit
echo 'export NGC_PYTORCH=nvcr.io/nvidia/pytorch:25.01-py3' >> ~/.bashrc && source ~/.bashrc
newgrp docker                            # use docker without sudo in this shell
docker pull $NGC_PYTORCH &               # ~10 GB: start it now, it downloads while you do step 2
```

## 2. Read the GPU's vital signs
```bash
nvidia-smi
```
Find each item on the screen and write down the value:

| Field | Your value | What it means |
|---|---|---|
| Driver Version | | Kernel driver installed on the host |
| CUDA Version | | The **highest** CUDA version this driver supports. It is *not* the installed toolkit (Lab 02) |
| Name | | GPU model |
| Persistence-M | | Keeps the driver loaded when no process is using the GPU (faster job start) |
| Perf | | P-state: P0 = max performance, P8 = idle |
| Pwr: Usage/Cap | | Current draw vs power limit (W) |
| Memory-Usage | | Framebuffer (VRAM) used / total |
| GPU-Util | | % of time *any* kernel was running (Lab 04 shows why this misleads) |
| Compute M. | | Compute mode (Default / Exclusive_Process / Prohibited) |
| MIG M. | | MIG mode (N/A on L4: MIG needs A100/H100-class GPUs) |

Now query the same data the way scripts and monitoring do:
```bash
nvidia-smi --query-gpu=name,uuid,serial,pci.bus_id,driver_version,vbios_version,compute_cap,memory.total,power.limit,clocks.max.sm --format=csv
nvidia-smi -q | less                           # the full report: search with /Clocks, /Power, /ECC, /Retired
nvidia-smi -q -d PERFORMANCE                    # clock throttle reasons ("clocks event reasons")
nvidia-smi dmon -s pucm -c 10                   # 10 one-second samples: power, util, clocks, memory
```

> [!NOTE]
> **What this teaches:** operators identify GPUs by **UUID** and **PCI bus ID**, not by index, because the index can change across reboots. When you RMA a GPU you quote its **serial**. `--query-gpu ... --format=csv` is the basis of every homemade monitoring script.

## 3. Topology: how is this GPU connected?
```bash
nvidia-smi topo -m
lspci | grep -i nvidia
sudo lspci -vv -s $(nvidia-smi --query-gpu=pci.bus_id --format=csv,noheader | head -1 | cut -c5-) | grep -E "LnkCap|LnkSta"
```
On one GPU, `topo -m` is boring: it only shows CPU/NUMA affinity. The `LnkSta` line shows the **PCIe generation and width** the GPU actually negotiated (e.g. `Speed 16GT/s, Width x16` = Gen4 x16).

> [!TIP]
> Save this output. In [Lab 07](lab-07-multi-gpu-nccl.md) you'll compare it with an 8-GPU HGX node, where the matrix fills up with `NV18` (18 NVLink connections between every GPU pair via NVSwitch).

## 4. Measure: CPU vs GPU, precision, and memory bandwidth
```bash
docker run --rm --gpus all --ipc=host -v ~/scripts:/s $NGC_PYTORCH python /s/matmul_bench.py --all
```
In a **second SSH window**, watch the GPU while it runs:
```bash
nvidia-smi dmon -s pucm
```

Record your results:

| Measurement | Your result | Rough L4 expectation* |
|---|---|---|
| CPU FP32 matmul (4 vCPU) | GFLOPS | ~50–200 GFLOPS |
| GPU FP32 (no TF32) | TFLOPS | ~20–30 |
| GPU TF32 | TFLOPS | higher than FP32 |
| GPU FP16 / BF16 (Tensor Cores) | TFLOPS | ~100+ (datasheet dense ~121) |
| GPU memory bandwidth | GB/s | ~250 (datasheet 300) |
| Host → GPU (PCIe) | GB/s | ~20–25 (Gen4 x16) |

\*Ballpark figures: measured values are usually 60–90% of datasheet peak. Datasheets often quote **sparse** Tensor Core TFLOPS, which are 2× the dense number. Always check which one you're reading.

> [!NOTE]
> **What this teaches** (this is the core of AIIO 1.8):
> 1. **Parallelism:** the GPU's thousands of cores make it 100×+ faster than a few CPU cores on matrix maths.
> 2. **Tensor Cores + lower precision:** FP16/BF16 runs several times faster than FP32 on the *same* chip. This is why mixed precision (Lab 03) and FP8/FP4 (Hopper/Blackwell) matter so much.
> 3. **Memory hierarchy:** on-GPU memory is ~10× faster than the PCIe link. Moving data *to* the GPU is expensive, so good pipelines keep data on the GPU. NVLink (900 GB/s on H100, 1.8 TB/s on Blackwell) exists because PCIe is too slow for GPU-to-GPU traffic.

## 5. (Optional) Compare with a T4
If you also have g4dn quota, repeat step 4 on `g4dn.xlarge` with `NGC_PYTORCH=nvcr.io/nvidia/pytorch:24.12-py3`. You'll see that TF32 and BF16 give **no** speedup on Turing (BF16 isn't supported at all). Hardware generation matters, which is AIIO 1.6/2.1.

## Challenge questions
1. `nvidia-smi` shows "CUDA Version 12.8" but the container has CUDA 12.6. Is that a problem? What about the reverse?
2. Why did FP16 matmul run faster than FP32 on the same GPU?
3. Your GPU-to-GPU memory copy hit ~250 GB/s but host-to-GPU only ~25 GB/s. What does that mean for data loading in training?
4. A colleague quotes "L4 = 485 TFLOPS FP8". Is that dense or sparse? How would you check?

<details><summary>Answers</summary>

1. Not a problem: the driver supports CUDA ≤ its reported version (backward compatible). The reverse (container needs a newer CUDA than the driver supports) fails unless you use the data-center **forward-compatibility** package. See Lab 02.
2. FP16 uses Tensor Cores and moves half the bytes. Tensor Cores do matrix multiply-accumulate in hardware, many times more per clock than CUDA cores do in FP32.
3. The data pipeline must stage and prefetch: pinned memory, asynchronous copies, multiple DataLoader workers, or GPU-side decoding (DALI). Otherwise the GPU waits on the host. Lab 03 makes you feel this with `--workers 0`.
4. It's sparse (2:4 structured sparsity). The dense figure is half. NVIDIA datasheets mark sparse figures with an asterisk/footnote.
</details>

## Teardown
```bash
exit                                   # leave the VM
cd labs/00-setup/aws && ./gpu-down.sh && ./gpu-status.sh
```

## Lab notes
*Record your numbers, anything that differed from this guide, and what surprised you.*
