# 02 · Compute Architecture: CPU vs GPU

> **Used by:** NCA-AIIO 1.8, 2.1 · NCP-AII (heavily)
> **Lab:** 🧪 [Lab 01 – GPU First Contact](../labs/lab-01-gpu-first-contact.md) (you will measure CPU vs GPU yourself)

## Learning objectives
- Explain the design difference between a **latency-optimised** CPU and a **throughput-optimised** GPU.
- Name the parts of a GPU (SM, CUDA core, Tensor Core, warp, HBM, L2) and say what each does.
- Choose the right number format (FP32, TF32, BF16, FP8, FP4, INT8) for a job.
- Use **arithmetic intensity** to predict whether a workload is compute-bound or memory-bound.
- Explain why CPUs are still essential in GPU servers, and what Grace and NVLink-C2C change.

---

## 1. Two design philosophies

| | **CPU** | **GPU** |
|---|---|---|
| Optimised for | **Latency**: finish *one* task as fast as possible | **Throughput**: finish *many* tasks per second |
| Cores | Few (8–192), large and complex | Thousands of simpler cores (an H100 has 16,896 FP32 CUDA cores) |
| Per-core tricks | Out-of-order execution, branch prediction, speculative execution, big caches | Minimal control logic per core. Hides memory latency by switching between thousands of threads |
| Parallelism | A handful of threads plus SIMD (AVX-512) | **SIMT**: groups of 32 threads (**warps**) run the same instruction |
| Memory | DDR5, high capacity (TBs) but about 0.3–0.6 TB/s per socket | **HBM**, smaller (80–288 GB) but **3–8 TB/s** |
| Good at | Operating systems, databases, branchy logic, serial code, I/O, orchestration | Dense linear algebra, graphics, AI, simulation, anything **data-parallel** |
| AI role | Data loading and preprocessing, feeding the GPUs, running the scheduler and network stack | The matrix math in training and inference |

**Analogy:** a CPU is a few PhD mathematicians who can solve any problem quickly one at a time. A GPU is a stadium full of students who each do simple arithmetic, all at once. Multiplying two 10,000 × 10,000 matrices takes 2 × 10¹² simple operations, and the stadium wins by orders of magnitude.

🎯 **Exam trap:** GPUs do not replace CPUs. Every GPU server still has CPUs. The CPU is the **host** that runs the OS and launches work (**kernels**) on the GPU, the **device**.

---

## 2. Inside an NVIDIA GPU

```mermaid
flowchart TB
  subgraph GPU["GPU (e.g., H100 SXM)"]
    direction TB
    subgraph GPC["GPCs (Graphics Processing Clusters)"]
      SM1["SM: Streaming Multiprocessor<br/>• 128 FP32 CUDA cores<br/>• 4 Tensor Cores<br/>• warp schedulers<br/>• register file<br/>• L1 / shared memory"]
      SM2["SM ..."]
      SM3["SM ... (132 SMs on H100 SXM)"]
    end
    L2["L2 cache (50 MB on H100)"]
    HBM["HBM3 stacks: 80 GB @ 3.35 TB/s"]
    NVL["NVLink ports: 900 GB/s"]
    PCIE["PCIe Gen5 x16 to host CPU"]
  end
  GPC --> L2 --> HBM
  GPU --- NVL
  GPU --- PCIE
```

| Component | What it does | Why you care |
|---|---|---|
| **SM (Streaming Multiprocessor)** | The basic compute block. It holds cores, schedulers, registers and L1 cache | GPUs scale by SM count. DCGM reports "SM active" |
| **CUDA core** | Executes scalar FP32/INT32 operations | General parallel math |
| **Tensor Core** | Executes small **matrix multiply-accumulate** (D = A×B + C) per clock | **This is where AI throughput comes from.** It is about 10–30× faster than CUDA cores for GEMMs |
| **Warp** | 32 threads that execute in lockstep | When threads in a warp take different branches, performance drops |
| **Shared memory / L1** | Fast on-chip scratchpad per SM | Kernels such as FlashAttention tile data here to avoid HBM trips |
| **L2 cache** | Shared across all SMs | Reduces traffic to HBM |
| **HBM (High Bandwidth Memory)** | DRAM dies stacked beside the GPU die on a silicon interposer | Its capacity limits model size and its bandwidth limits decode speed |
| **NVLink** | High-speed GPU-to-GPU link | Multi-GPU training and inference (→ [05](05-networking-for-ai.md)) |
| **Copy engines** | DMA engines that move data while the SMs compute | Overlap communication with compute |
| **RT cores / NVENC / NVDEC** | Ray tracing, video encode and decode | Graphics and video GPUs (L40S, RTX). Mostly absent from training parts |

### The CUDA programming model in brief
- The **host** (CPU) allocates GPU memory, copies data, and launches a **kernel**: a function run by many GPU threads.
- Threads are grouped into **blocks**, and blocks into a **grid**. Each block runs on one SM.
- **CUDA (2006)** is NVIDIA's parallel computing platform and the reason NVIDIA dominates. The libraries built on it, called **CUDA-X** (cuBLAS, cuDNN, NCCL …), are a moat of nearly 20 years of software (→ [04](04-nvidia-software-stack.md)).

### Tensor Core generations

| Generation | GPU architecture | Formats it added |
|---|---|---|
| 1st | Volta V100 (2017) | FP16 |
| 2nd | Turing T4 (2018) | INT8, INT4 |
| 3rd | Ampere A100 (2020) | **TF32, BF16**, FP64, structured sparsity |
| 4th | Hopper H100 (2022) | **FP8** + **Transformer Engine** |
| 5th | Blackwell B200 (2024) | **FP4 / FP6**, 2nd-gen Transformer Engine (micro-tensor scaling, NVFP4) |
| 6th | Rubin (2026) | Further low-precision gains (NVFP4) |

**Transformer Engine** is hardware plus software that picks FP8 or FP16 (or FP4 on Blackwell) per layer and manages the scaling factors, so you get low-precision speed without losing accuracy.

---

## 3. Number formats (precision)

Fewer bits means more operations per second, less memory and less energy, but less range or precision.

| Format | Bits | Typical use | Notes |
|---|---|---|---|
| **FP64** (double) | 64 | HPC and scientific simulation | Not needed for AI. Blackwell Ultra greatly reduces FP64 throughput |
| **FP32** (single) | 32 | Classic training, master weights | The baseline |
| **TF32** | 19 effective (stored as 32) | Default for FP32 matmuls on Ampere and later | FP32 range with FP16 precision. Speeds up FP32 code with no code change |
| **FP16** (half) | 16 | Mixed-precision training, inference | Small range, so it needs **loss scaling** |
| **BF16** (bfloat16) | 16 | **Default for modern training** | Same range as FP32 with less precision. No loss scaling needed |
| **FP8** (E4M3 / E5M2) | 8 | Training and inference on Hopper and later | About 2× BF16 throughput. Needs Transformer Engine scaling |
| **INT8** | 8 | Quantized inference | Needs calibration |
| **FP6 / FP4 (NVFP4)** | 6 / 4 | Inference, and increasingly training, on Blackwell and later | About 2× FP8 throughput. Memory per parameter is ¼ of BF16 |
| **INT4** | 4 | Weight-only quantized LLM inference | AWQ, GPTQ methods |

- **Mixed precision** means computing in low precision (BF16 or FP8) while keeping a high-precision (FP32) master copy of the weights for the updates. This is standard for training.
- **Structured sparsity (2:4)** zeroes 2 of every 4 weights so Tensor Cores can skip them. It doubles peak throughput.
  🎯 Datasheet "with sparsity" figures are **2× the dense figure**, so always compare dense to dense.

---

## 4. The memory hierarchy (bandwidth is everything)

| Level | Typical capacity | Approximate bandwidth | Latency |
|---|---|---|---|
| Registers | ~256 KB per SM | Highest | ~1 cycle |
| L1 / shared memory | ~256 KB per SM | ~30+ TB/s aggregate | ~30 cycles |
| L2 cache | 50–126 MB | ~10 TB/s | ~200 cycles |
| **HBM** (GPU memory) | 80–288 GB | **3.35 TB/s (H100) → 4.8 (H200) → 8 (B200)** | ~500 ns |
| NVLink to a peer GPU | the other GPU's HBM | 900 GB/s (H100) / 1.8 TB/s (B200) per GPU | µs |
| **NVLink-C2C** to a Grace CPU | 480 GB+ LPDDR5X | 900 GB/s | µs |
| **PCIe Gen5 x16** to the host | host DDR5 (TBs) | ~64 GB/s each way (~128 bidirectional) | µs |
| Network (InfiniBand / Ethernet) | the whole cluster | 400–800 Gb/s per NIC (50–100 GB/s) | µs |
| Local NVMe / shared storage | TBs to PBs | GB/s per drive, aggregate up to TB/s | 10 µs–ms |

🎯 Notice the cliff: **HBM at about 3,350 GB/s versus PCIe at about 64 GB/s**, a gap of roughly 50×. Moving data to the GPU is expensive, so keep data on the GPU. This is the motivation for NVLink, NVLink-C2C, GPUDirect RDMA and GPUDirect Storage.

### Memory types
| Type | Where | Trait |
|---|---|---|
| **HBM2e/HBM3/HBM3e/HBM4** | Data center GPUs | Stacked DRAM. Highest bandwidth, expensive |
| **GDDR6/GDDR7** | Graphics GPUs (L40S, RTX, L4) | Cheaper and lower bandwidth (~0.3–1.8 TB/s) |
| **DDR5** | x86 server CPUs | High capacity, moderate bandwidth |
| **LPDDR5X** | Grace CPU | High bandwidth per watt. Up to about 500 GB/s per Grace |

---

## 5. Compute-bound vs memory-bound (roofline thinking)

**Arithmetic intensity = FLOPs performed ÷ bytes moved from memory.**

- The **ridge point** of a GPU is peak FLOPS ÷ memory bandwidth. For an H100: about 1,000 TFLOPS (BF16 dense) ÷ 3.35 TB/s ≈ **~300 FLOPs per byte**.
- A workload **above** the ridge point is **compute-bound**, so more Tensor Core FLOPS help. Examples: large-batch training GEMMs, LLM prefill.
- A workload **below** it is **memory-bound**, so more HBM bandwidth helps. Examples: LLM decode at small batch, element-wise operations, embedding lookups.

This explains several things:
- Why the **H200** (the same compute as the H100 but 4.8 TB/s and 141 GB of HBM) is much faster at LLM inference.
- Why **batching** improves inference efficiency: each weight read from memory serves more tokens.
- Why "GPU utilisation 100%" can still mean poor efficiency (→ [AIIO GPU monitoring](../nca-aiio/03-ai-operations/03-gpu-monitoring.md)).

---

## 6. Why CPUs still matter

- **Amdahl's law:** speedup is limited by the serial part. If 10% of a job is serial, the maximum speedup is 10× no matter how many GPUs you add.
- The CPU handles **data loading, decoding and augmentation**. Starved GPUs are a classic bottleneck, and the fix is more CPU cores, NVIDIA DALI, or GPU-side preprocessing.
- The CPU runs the OS, drivers, the container runtime, the scheduler agent and the network stack, unless a DPU offloads it (→ [05](05-networking-for-ai.md#8-dpus-and-supernics)).
- A typical DGX ratio is 2 high-core-count CPUs per 8 GPUs, with about **2× GPU memory in system RAM**.

### Grace CPU and superchips
- **Grace** is NVIDIA's Arm CPU: 72 Arm Neoverse V2 cores and up to 480 GB of LPDDR5X.
- **NVLink-C2C** is a chip-to-chip coherent link at **900 GB/s**, about 7× PCIe Gen5. The CPU and GPU share one coherent memory space.
- **GH200** = Grace + Hopper. **GB200** = Grace + 2 Blackwell GPUs. **GB300** = Grace + 2 Blackwell Ultra GPUs. **Vera** is the next-generation CPU paired with **Rubin** GPUs.
- These suit workloads that need more memory than HBM holds: big recommender embeddings, large-context inference, and graph analytics.

### Form factors
| Form factor | What it is | Power | GPU-to-GPU |
|---|---|---|---|
| **SXM** | Mezzanine module on an HGX baseboard | 700 W (H100) to 1,000–1,400 W (Blackwell) | Full NVLink through NVSwitch, all-to-all |
| **PCIe card** | Standard slot (H100 PCIe, H100 NVL, L40S, L4) | 72–600 W | PCIe only, or an NVLink bridge between pairs |
| **Superchip / NVL rack** | CPU and GPUs on one board, NVLink across the rack | ~2.7 kW per GB200 superchip | 72 GPUs in one NVLink domain |

---

## 7. Other accelerators (for context)
- **DPU** (Data Processing Unit, e.g. BlueField): offloads networking, storage and security from the CPU (→ [05](05-networking-for-ai.md#8-dpus-and-supernics)).
- **TPU / custom ASICs** (Google TPU, AWS Trainium/Inferentia): fixed-function AI chips. They are efficient but lack the CUDA ecosystem.
- **FPGA:** reprogrammable logic for niche low-latency use.

---

## Check yourself
1. Why can a GPU tolerate high memory latency when a CPU can't?
2. What does the Tensor Core compute, and since which architecture has it supported FP8?
3. A datasheet says "4 PFLOPS FP8 with sparsity." What is the dense figure?
4. Why is LLM decode at batch size 1 memory-bound?
5. What does NVLink-C2C give a GB200 that PCIe cannot?

<details><summary>Answers</summary>

1. It keeps thousands of threads in flight. When one warp waits on memory, the scheduler switches to another warp at no cost, which hides the latency. A CPU has few threads, so it relies on big caches and speculation instead.
2. A matrix multiply-accumulate (D = A×B + C) on small tiles. FP8 arrived with **Hopper (H100)**.
3. **About 2 PFLOPS dense.** Sparsity figures are 2× dense.
4. Each token needs every weight read from HBM once, for only about 2 FLOPs per parameter. That intensity is far below the ridge point, so bandwidth limits speed.
5. A coherent 900 GB/s link (about 7× PCIe Gen5) that lets the GPU use the CPU's LPDDR5X as an extension of its memory.
</details>

## References
- NVIDIA H100 Tensor Core GPU architecture whitepaper: https://resources.nvidia.com/en-us-tensor-core
- NVIDIA Blackwell architecture: https://www.nvidia.com/en-us/data-center/technologies/blackwell-architecture/
- Intel, *CPU vs GPU: What's the difference?*: https://www.intel.com/content/www/us/en/products/docs/processors/cpu-vs-gpu.html
- NVIDIA, *CUDA C++ Programming Guide*: https://docs.nvidia.com/cuda/cuda-c-programming-guide/
