# D1-02 · GPU vs CPU Architectures

> **Exam:** NCA-AIIO · Domain 1 · Objective **1.8**
> **Deep dive first:** [F02 Compute architecture](../../00-fundamentals/02-compute-architecture-cpu-gpu.md)
> **Lab:** 🧪 [Lab 01 – GPU first contact](../../labs/lab-01-gpu-first-contact.md): measure the CPU vs GPU speed-up yourself

## What the exam wants
Compare and contrast CPU and GPU architectures: **design goals, core counts, parallelism model, memory, and which workloads suit each.** Know that they **work together** (host + device).

---

## The comparison table to memorise

| Attribute | CPU | GPU |
|---|---|---|
| Design goal | **Low latency** for serial tasks | **High throughput** for parallel tasks |
| Cores | Tens to ~192 complex cores | Thousands of simple cores (CUDA cores) + **Tensor Cores** |
| Control logic and cache per core | Large: branch prediction, out-of-order, big L1/L2/L3 | Small. Latency is hidden by massive multithreading (warps) |
| Execution model | MIMD (each core runs its own instruction stream) + SIMD units | **SIMT**: 32-thread warps execute the same instruction |
| Memory | DDR5: large capacity (TBs), ~0.3–0.6 TB/s per socket | **HBM**: 80–288 GB, **3–8 TB/s** |
| Strengths | OS, control flow, I/O, databases, single-thread performance | Matrix math, DL training and inference, simulation, rendering |
| Weaknesses | Limited parallel throughput | Branchy or serial code, small problems, needs data moved to it |
| In AI systems | **Host**: runs the OS, schedules work, loads and preprocesses data, networking | **Device**: runs the kernels (GEMMs, convolutions, attention) |
| Energy efficiency for AI | Low | **High** (far more operations per watt on parallel math) |

```mermaid
flowchart LR
  subgraph CPU["CPU: few big cores"]
    direction TB
    C1[Core + big cache]
    C2[Core + big cache]
    C3[Core + big cache]
    C4[Core + big cache]
  end
  subgraph GPU["GPU: thousands of small cores in SMs"]
    direction TB
    S1[SM: 128 cores + Tensor Cores]
    S2[SM ...]
    S3[SM ...]
    S4["... ×132 (H100)"]
  end
  CPU -- "PCIe / NVLink-C2C:<br/>launch kernels, move data" --> GPU
```

## Key points with the reasons behind them
1. **Why GPUs win at AI:** neural networks are mostly **matrix multiplications**, millions of independent multiply-adds. That is *data parallelism*, which fits thousands of cores. Tensor Cores do whole small matrix blocks per clock.
2. **Why GPUs need HBM:** feeding thousands of cores takes enormous bandwidth. LLM inference (decode) is often **memory-bandwidth-bound**.
3. **Why CPUs remain essential:** Amdahl's law (the serial part limits speed-up), data loading and augmentation, orchestration, the OS and drivers. A starved GPU (CPU bottleneck) shows low utilisation.
4. **Grace CPU + NVLink-C2C (900 GB/s, coherent)** removes the PCIe bottleneck between CPU and GPU, giving a shared memory pool (GH200, GB200).
5. **DPUs** are a third processor: they offload infrastructure tasks from the CPU (→ [D2-05](../02-ai-infrastructure/05-dpu.md)).

## Exam scenarios
| Scenario | Best processor | Why |
|---|---|---|
| Running the Linux OS and the Slurm daemon | CPU | Serial and control-heavy |
| Training a transformer | GPU | Massively parallel GEMMs |
| JPEG decoding and augmentation of training images | CPU, or the GPU via **DALI** | Traditionally CPU. DALI moves it to the GPU to remove the bottleneck |
| A database transaction with lots of branching | CPU | Latency-sensitive branching |
| Large-scale ETL with pandas-style operations | GPU via **RAPIDS cuDF** | Data-parallel columnar operations |
| Offloading OVS, firewall and storage virtualisation | **DPU** | Infrastructure offload |

🎯 **Traps**
- "GPUs have fewer but more powerful cores" is the opposite of the truth.
- "GPUs replace CPUs in AI servers" is false. Every GPU server has CPUs (DGX H100: 2× Xeon).
- "Higher GPU clock speed is the main reason GPUs are faster": no. It is **parallelism + Tensor Cores + memory bandwidth**. GPU clocks (~1.5–2 GHz) are lower than CPU clocks (~3–5 GHz).
- Tensor Cores (AI matrix math) are not CUDA cores (general FP32/INT32) and not RT cores (ray tracing).

## Check yourself
1. Which GPU unit accelerates matrix multiply-accumulate operations for deep learning?
   A) RT core  B) CUDA core  C) Tensor Core  D) Copy engine
2. Why does a GPU tolerate memory latency better than a CPU?
   A) Larger caches  B) It switches among many warps to hide latency  C) Higher clock speed  D) Branch prediction
3. Which memory technology gives data center GPUs multi-TB/s bandwidth?
   A) DDR5  B) GDDR6  C) HBM  D) NVMe
4. A data loader keeps GPUs at 35% utilisation while CPU cores are pegged at 100%. What is the most likely fix?
   A) Faster GPUs  B) More CPU cores or GPU-accelerated data loading (DALI)  C) More HBM  D) Lower precision
5. What does SIMT stand for and mean?

<details><summary>Answers</summary>

1. **C**.
2. **B**.
3. **C**.
4. **B**: it's a CPU-side input pipeline bottleneck.
5. **Single Instruction, Multiple Threads**: groups of 32 threads (a warp) execute the same instruction on different data.
</details>
