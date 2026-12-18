# NCA-AIIO Cheatsheet: the Night-Before Review

> 50 questions · 60 min · D1 Essential AI Knowledge **38%** · D2 AI Infrastructure **40%** · D3 AI Operations **22%**
> This page is a *memory jogger*. Every line links back to the full note if it doesn't make sense.

## D1: Essential AI Knowledge

**AI ⊃ ML ⊃ DL ⊃ Generative AI / LLMs.**
- ML learns patterns from data.
- DL = multi-layer neural networks.
- GenAI *creates* content.
- Agentic AI = models that plan and act with tools.
- **RAG** = retrieve your documents at query time and feed them into the prompt, so there's no retraining.
→ [F01](../00-fundamentals/01-ai-ml-dl-foundations.md)

**Why AI took off:** GPU compute + big data + better algorithms (transformers) + mature software (CUDA, frameworks).

| | CPU | GPU |
|---|---|---|
| Design goal | Low latency per thread | High throughput across thousands of threads |
| Cores | Tens of complex cores | Thousands of simple cores in SMs + **Tensor Cores** |
| Good at | Serial, branchy logic, OS, orchestration | Matrix maths: training and inference |
| Memory | DDR (hundreds of GB/s) | **HBM** (TB/s) |
→ [AIIO 1.8](01-essential-ai-knowledge/02-gpu-vs-cpu.md)

| | Training | Inference |
|---|---|---|
| Work | Forward + **backward** + optimizer update, many epochs | Forward pass only |
| Memory | Weights + gradients + optimizer state + activations | Weights + **KV cache** (LLMs) |
| Metric | Time-to-train, throughput (samples/s) | **Latency (TTFT, TPOT)**, throughput (tokens/s), cost per token |
| Scale | Many GPUs, tightly coupled (NVLink + IB) | Often 1–8 GPUs per replica, many replicas |
→ [AIIO 1.2](01-essential-ai-knowledge/03-training-vs-inference.md) · 🧪 [Lab 03](../labs/lab-03-training-vs-inference.md)

**Precision:** FP64 (HPC) → FP32 → TF32 (Ampere+) → FP16/BF16 (mixed precision) → FP8 (Hopper/Ada) → FP4 (Blackwell). Lower precision = more FLOPS, less memory, needs care to keep accuracy. Datasheet "with sparsity" = **2× the dense number**.

**GPU generations:**

| Architecture | Example GPUs | What it introduced |
|---|---|---|
| Volta | V100 | 1st-gen Tensor Cores |
| Turing | T4 | Inference workhorse |
| Ampere | A100 | **MIG, TF32, BF16**, sparsity, NVLink3 600 GB/s |
| Ada Lovelace | L4, L40S | FP8 for inference and graphics |
| Hopper | H100, H200 | **Transformer Engine FP8**, NVLink4 900 GB/s; H200 = 141 GB HBM3e |
| Blackwell | B200, GB200 | **FP4**, 2nd-gen Transformer Engine, NVLink5 1.8 TB/s |
| Blackwell Ultra | B300, GB300 | More HBM, more FP4 |
| Rubin | Vera Rubin | Next generation |

**Grace** = NVIDIA Arm CPU. **NVLink-C2C** = 900 GB/s CPU↔GPU link (Grace Hopper/Blackwell superchips).

**Software stack (bottom → top):**
1. Driver
2. CUDA
3. CUDA-X libraries: cuBLAS, cuDNN, **NCCL** (collectives), DALI (data loading), RAPIDS (cuDF/cuML data science)
4. Frameworks: PyTorch, JAX
5. **NeMo** (build, customise and align LLMs)
6. **TensorRT / TensorRT-LLM** (inference optimiser)
7. **Triton** / Dynamo (serving)
8. **NIM** (pre-packaged optimised inference microservices, OpenAI-style APIs)

Packaging and support: **NGC** = catalog of containers, models and charts. **NVIDIA AI Enterprise** = the supported, secured, production-branch software suite.
→ [F04](../00-fundamentals/04-nvidia-software-stack.md) · [AIIO 1.1/1.6/1.7](01-essential-ai-knowledge/04-nvidia-stack-solutions-lifecycle.md)

**Driver/CUDA rule:** a newer driver runs older CUDA (backward compatible). A newer CUDA on an older driver needs the **forward-compatibility** package (data-center GPUs only). `nvidia-smi` "CUDA Version" = the *max* the driver supports. → 🧪 [Lab 02](../labs/lab-02-software-stack-containers.md)

## D2: AI Infrastructure

**Systems:**

| System | What it is |
|---|---|
| **HGX** | 8-GPU baseboard that OEMs build into servers |
| **DGX** | NVIDIA's complete system. DGX H100 = 8× H100 + 4 NVSwitch + 8× 400G compute NICs, ~10.2 kW |
| **MGX** | Modular reference server design for OEMs |
| **GB200 NVL72** | 72 Blackwell GPUs + 36 Grace CPUs in **one NVLink domain**. 18 compute trays + 9 NVLink switch trays, ~120–132 kW, liquid-cooled |
| **DGX SuperPOD** | Reference architecture built from scalable units: DGX + networking + storage + software |
→ [F03](../00-fundamentals/03-nvidia-hardware-platforms.md) · [AIIO 2.1/2.2/2.5](02-ai-infrastructure/01-hardware-requirements-and-scaling.md)

**Scale-up** (more GPUs in one NVLink domain) vs **scale-out** (more nodes over InfiniBand/Ethernet). Parallelism:
- **Tensor and expert parallelism** stay inside NVLink.
- **Pipeline parallelism** can span nodes.
- **Data parallelism** spans the cluster (gradient all-reduce).

**The four networks of an AI cluster:**
1. **Compute (east-west)** GPU fabric: IB or RoCE, rail-optimised, about 1 NIC per GPU.
2. **Storage.**
3. **In-band management** (SSH, provisioning).
4. **Out-of-band management** (BMC: IPMI/Redfish).
→ [F05](../00-fundamentals/05-networking-for-ai.md#4-the-four-networks-of-an-ai-cluster)

| | InfiniBand (Quantum-2 NDR 400G, Quantum-X800 XDR 800G) | Ethernet for AI (Spectrum-X: Spectrum-4 + BlueField-3 SuperNIC) |
|---|---|---|
| Lossless | Native credit-based flow control | **RoCE v2** + PFC/ECN + adaptive routing and congestion control |
| Managed by | Subnet Manager / **UFM** | NetQ / Cumulus / standard tools |
| Strength | Lowest latency, **SHARP** in-network reduction | Ethernet operations skills, multi-tenant cloud |

**GPUDirect:**
- **RDMA:** the NIC reads and writes GPU memory directly.
- **Storage (GDS):** NVMe/NVMe-oF ↔ GPU memory, with no CPU bounce buffer.
- **P2P:** GPU ↔ GPU.

**NCCL** picks NVLink/NVLS inside a node and IB/RoCE between nodes. → 🧪 [Lab 07](../labs/lab-07-multi-gpu-nccl.md)

**DPU (BlueField-3):** Arm cores + ConnectX NIC + accelerators. It **offloads, accelerates and isolates** networking, storage and security from the host CPU (a zero-trust boundary). Programmed with **DOCA**. A **SuperNIC** is a DPU-class NIC tuned for east-west AI traffic. → [AIIO 2.10](02-ai-infrastructure/05-dpu.md)

**Storage:**
- Parallel file systems (Lustre, GPFS/Storage Scale, WEKA, VAST, DDN) for throughput and **checkpoints**.
- Local NVMe cache.
- Object storage for data lakes.
→ [F06](../00-fundamentals/06-storage-for-ai.md)

**Power and cooling:**
- **PUE = total facility power ÷ IT power** (1.0 is ideal).
- AI racks run **40–130+ kW** vs 5–10 kW for enterprise racks, so **direct-to-chip liquid cooling** is needed. Rear-door heat exchangers are a bridge; immersion is a niche option.
- GPUs at full load sit at their **power limit**. Clocks drop when power- or thermal-limited.
→ [AIIO 2.3/2.6](02-ai-infrastructure/02-power-cooling-facilities.md) · 🧪 [Lab 09](../labs/lab-09-power-thermal-telemetry.md)

**On-prem vs cloud:**

| | On-prem | Cloud |
|---|---|---|
| Spending | CapEx | OpEx |
| Wins when | High sustained utilisation; data gravity, sovereignty or compliance | Elastic, fast to start, no facility needed |
| Other options | Hybrid; DGX Cloud and NVIDIA Cloud Partners | |
→ [AIIO 2.4](02-ai-infrastructure/03-on-prem-vs-cloud.md)

## D3: AI Operations

**Monitoring stack:** **DCGM** (health, diagnostics, telemetry, policies) → **dcgm-exporter** → Prometheus → Grafana. `nvidia-smi` is for a single node.

**`dcgmi diag` levels:**
- `-r 1`: quick, before a job.
- `-r 2`: medium, after maintenance.
- `-r 3/4`: long burn-in and acceptance.
→ 🧪 [Lab 04](../labs/lab-04-gpu-monitoring-dcgm.md)

**Metrics:**
- **GPU-Util ≠ efficiency.** It only means "a kernel was running".
- Real efficiency shows in **SM_ACTIVE**, **SM_OCCUPANCY**, **TENSOR_ACTIVE** and **DRAM_ACTIVE** (DCGM profiling fields 1002/1003/1004/1005), plus power.
- Also watch temperature, power, memory used, ECC/row remap, PCIe replays, NVLink errors and clock event reasons.

**XIDs to know:**

| XID | Meaning |
|---|---|
| 13, 31, 43 | Usually the application (exception, page fault, GPU stopped) |
| 48 | Double-bit ECC |
| 63/64 | Row remapping |
| 74 | NVLink |
| **79** | GPU fell off the bus (hardware, PCIe, power, thermal) |
| 94/95 | Contained / uncontained ECC |
| 119/120 | GSP firmware |
→ [AIIO 3.3](03-ai-operations/03-gpu-monitoring.md)

**Orchestration:**

| Tool | Role |
|---|---|
| **Slurm** | HPC batch, gang scheduling. Request GPUs with `--gres=gpu:N`. `sbatch`/`srun`/`squeue`/`scancel`. Drain a node before maintenance |
| **Kubernetes** | Services and inference. **Device plugin** advertises `nvidia.com/gpu` |
| **GPU Operator** | Automates driver, toolkit, device plugin, GFD, DCGM exporter and MIG manager |
| **Run:ai** | GPU scheduling and quotas on K8s |
| **Base Command Manager** | Cluster provisioning and management |
| **Mission Control** | AI-factory operations software |
→ [AIIO 3.2](03-ai-operations/02-orchestration-and-scheduling.md) · 🧪 [Lab 05](../labs/lab-05-kubernetes-gpu-operator.md), [Lab 06](../labs/lab-06-slurm-scheduling.md)

**GPU sharing:**

| Method | Isolation | GPUs | Typical use |
|---|---|---|---|
| **MIG** | Hardware (SMs, L2, memory); up to 7 instances | A100/H100/B200-class | Multi-tenant with QoS |
| **vGPU** | Per VM, through the hypervisor | Licensed GPUs | VMs and VDI |
| **Time-slicing** | **None** (no memory or fault isolation) | Any | Dev/test |
| **MPS** | Concurrent processes, cooperative | Volta+ | Many small CUDA processes |
| **Passthrough** | Whole GPU to one VM | Any | Max performance in a VM |
→ [AIIO 3.4](03-ai-operations/04-virtualization.md) · 🧪 [Lab 08](../labs/lab-08-mig-and-virtualization.md)

## 🎯 Top traps
1. "GPU at 100% util = fully used" ❌. Check SM_ACTIVE and Tensor activity.
2. "`nvidia-smi` CUDA Version = installed toolkit" ❌. It's the driver's *max*.
3. Sparse TFLOPS quoted as dense ❌. Halve them.
4. Time-slicing gives isolation ❌. Only MIG (hardware) or vGPU (VM) do.
5. MIG on T4/L4 ❌. It needs A30/A100/H100/H200/B200-class GPUs.
6. Management traffic on the compute fabric ❌. Keep the four networks separate.
7. Tensor parallelism across nodes over Ethernet ❌. Keep it in the NVLink domain.
8. PUE of 0.9 ❌. PUE ≥ 1.0 always.
9. DPU = faster NIC only ❌. It's offload + **isolation** + programmability (DOCA).
10. NVL72 = 72 compute trays ❌. It's **18** compute trays (4 GPUs + 2 Grace each) + 9 switch trays.
