# D2-01 · Hardware Requirements, Scaling & Cluster Components

> **Exam:** NCA-AIIO · Domain 2 (40%) · Objectives **2.1, 2.2, 2.5**
> **Deep dive first:** [F02 CPU vs GPU](../../00-fundamentals/02-compute-architecture-cpu-gpu.md) · [F03 Hardware platforms](../../00-fundamentals/03-nvidia-hardware-platforms.md) · [F05 §7 Parallelism](../../00-fundamentals/05-networking-for-ai.md#7-parallelism--why-the-network-matters)
> **Labs:** 🧪 [Lab 01](../../labs/lab-01-gpu-first-contact.md) (single-GPU limits) · 🧪 [Lab 07](../../labs/lab-07-multi-gpu-nccl.md) (multi-GPU scaling)

## What the exam wants
- **2.1** Pick hardware for a described AI task: GPU type, count, memory, interconnect, storage.
- **2.2** Explain how to scale GPU infrastructure up and out for training and inference.
- **2.5** Name the components of an accelerated cluster and the design considerations.

---

## 2.1 · Sizing: the five questions

```mermaid
flowchart LR
  M[1 Memory<br/>does the model fit?] --> C[2 Compute<br/>how fast must it run?]
  C --> I[3 Interconnect<br/>how much GPU-to-GPU traffic?]
  I --> S[4 Storage & data<br/>can we feed it?]
  S --> P[5 Power, cooling, budget<br/>can we host it?]
```

| Question | Rule of thumb |
|---|---|
| **1. Memory** | Inference ≈ **2 bytes × parameters** (FP16) + KV cache. FP8 halves it and FP4 quarters it. Full training ≈ **16–20 bytes × parameters** + activations |
| **2. Compute** | Training FLOPs ≈ 6 × params × tokens. Pick a precision (BF16/FP8/FP4) and a GPU generation |
| **3. Interconnect** | Model split across GPUs → NVLink. Multi-node training → 400–800G RDMA per GPU |
| **4. Storage** | Training → parallel FS with high read and checkpoint write. Inference → fast model load |
| **5. Facility** | kW per node or rack, air vs liquid, floor loading (→ [D2-02](02-power-cooling-facilities.md)) |

### Use case → hardware (the exam table)
| Use case | Typical hardware | Key reason |
|---|---|---|
| Pre-training a foundation LLM | Hundreds to thousands of **B200/B300 HGX** or **GB200/GB300 NVL72** racks, InfiniBand XDR / Spectrum-X, parallel FS | Maximum FLOPS, NVLink domain, non-blocking fabric |
| Full fine-tuning of a 7–70B model | 1–8 nodes of 8× H100/H200/B200 | Memory for optimizer states, NVLink |
| LoRA / QLoRA fine-tuning | 1 GPU to 1 node | Small trainable parameters |
| Large-LLM inference (70B+, long context) | **H200 / B200 / GB200** with NVLink | HBM capacity and bandwidth; tensor parallelism |
| Small/medium-model inference, vision, video analytics | **L40S, RTX PRO 6000 Server, L4** (PCIe, air-cooled) | Cost per stream, video encoders |
| Recommender systems | GPUs with large memory + **Grace** (coherent CPU memory) | Huge embedding tables |
| Classical ML / data analytics | GPUs with **RAPIDS** (even one GPU), plenty of CPU RAM | Data-parallel dataframes |
| Scientific HPC + AI | GPUs with strong **FP64** (H100/H200) | Double precision (Blackwell Ultra cuts FP64) |
| Virtual desktops, visualisation, digital twins | **L40S, RTX PRO** with vGPU | RT cores, graphics, vGPU support |
| Edge (factory, retail, robot) | **Jetson, IGX** | Power-efficient, rugged |

### Worked sizing examples
1. **Serve Llama-3-70B at FP16:** 140 GB of weights. One H100 (80 GB) is not enough. Use **2× H100 with tensor parallelism**, or quantize to FP8 (70 GB, which fits one H100 but leaves little room for the KV cache), or use **one H200 (141 GB)** at FP8 with plenty of KV-cache headroom.
2. **Full fine-tune of a 13B model with Adam:** 13B × 16 bytes ≈ **208 GB** + activations, so shard across at least 4× 80 GB GPUs with FSDP/ZeRO. One 8-GPU node is comfortable. With LoRA it fits on one 80 GB GPU.
3. **Pre-train 8B on 15T tokens:** 6 × 8e9 × 15e12 = 7.2e23 FLOPs. One H100 at about 400 TFLOPS effective gives ~1.8e9 s, i.e. **~500k GPU-hours**. On 1,024 GPUs that is about 20 days, before overhead.

---

## 2.2 · Scaling GPU infrastructure

### Up vs out
| | Scale up | Scale out |
|---|---|---|
| How | More or bigger GPUs in one NVLink domain (8-GPU HGX → 72-GPU NVL72) | More nodes connected by InfiniBand/Ethernet |
| Strength | Highest bandwidth (NVLink 900 GB/s – 1.8 TB/s per GPU), simplest programming | Near-unlimited size |
| Limit | Size of the NVLink domain; power and cooling per rack | Network bandwidth, latency and congestion; failures |
| Best for | Tensor and expert parallelism, large-model inference | Data and pipeline parallelism, massive training |

### Scaling training
- **Data parallel first** (simplest): add nodes, and each processes different batches. The cost is an all-reduce every step.
- **Add model parallelism** when the model doesn't fit: **tensor parallel inside a node / NVL72**, **pipeline parallel across nodes**, **expert parallel** for MoE.
- **Scaling efficiency** = actual speed-up ÷ ideal speed-up. Communication overhead, stragglers and storage limit it.
  - **Strong scaling:** same problem, more GPUs, aiming for a faster result.
  - **Weak scaling:** problem grows with the GPU count.
- **Building blocks:** NVIDIA SuperPOD **Scalable Units** (32 DGX nodes / 256 GPUs for H100/B200, or 8 NVL72 racks for GB200) keep the network, power and cooling design repeatable.
- **Reliability at scale:** more components mean more frequent failures. You need checkpointing, health checks (DCGM), automated node draining and replacement (Mission Control), and spare capacity.

### Scaling inference
- **Horizontal:** add model replicas behind a load balancer, and **autoscale** on queue depth, latency or GPU utilisation (Kubernetes HPA, Run:ai, NIM Operator).
- **Vertical / model-parallel:** split a large model across GPUs (tensor parallelism over NVLink).
- **Efficiency:** batching, quantization, KV-cache reuse, **disaggregated prefill/decode** (Dynamo).
- **Capacity planning:** peak requests/s × tokens per request, divided by tokens/s per GPU at the target latency, gives the GPU count. Add headroom and redundancy (N+1 replicas).
- **Fractional sharing** for small models: MIG, time-slicing, Run:ai fractions (→ [D3-04](../03-ai-operations/04-virtualization.md)).

### Common bottlenecks when you scale
| Symptom | Likely bottleneck |
|---|---|
| Throughput stops improving as nodes are added | Network bandwidth, oversubscription, NCCL configuration, a straggler |
| GPUs idle between steps | Data loader or storage, or CPU preprocessing |
| Long pauses every N minutes | Checkpoint writes to slow storage |
| Out-of-memory errors | Batch or model too large: use sharding, activation checkpointing, lower precision |
| Racks can't be filled | Power or cooling limits per rack |

---

## 2.5 · Components of an accelerated cluster

```mermaid
flowchart TB
  subgraph Mgmt["Management plane"]
    HN["Head / management nodes<br/>BCM, scheduler controller, monitoring"]
    LN["Login / submission nodes"]
  end
  subgraph Compute["Compute"]
    CN1["GPU node (8 GPUs, NVLink)"]
    CN2["GPU node ..."]
  end
  subgraph Net["Networks"]
    CF["Compute fabric (IB/Spectrum-X)"]
    SF["Storage fabric"]
    IB["In-band Ethernet"]
    OOB["OOB management"]
  end
  subgraph Store["Storage"]
    PFS[("Parallel FS")]
    NFS[("NFS / home")]
    OBJ[("Object")]
  end
  subgraph Fac["Facility"]
    PWR["Power: PDUs, UPS"]
    CLG["Cooling: CDUs, CRAHs"]
  end
  LN --> HN --> CN1
  CN1 --- CF --- CN2
  CN1 --- SF --- PFS
  CN1 --- IB
  CN1 -.- OOB
  PWR --> Compute
  CLG --> Compute
```

| Component | Role |
|---|---|
| **GPU compute nodes** | DGX/HGX/MGX servers or NVL72 racks |
| **Head / management nodes** | Provisioning (BCM), scheduler controller (slurmctld, K8s control plane), monitoring, DNS/DHCP/LDAP |
| **Login nodes** | Where users submit jobs. Kept off the compute nodes |
| **Storage** | Parallel FS for data and checkpoints, NFS for home, object storage for the data lake |
| **Networks** | Compute (east-west), storage, in-band, OOB |
| **Switches, cabling, optics** | Leaf/spine/core, DAC/AOC/transceivers, structured cabling |
| **Software stack** | OS image, drivers, CUDA, container runtime, NGC images, scheduler (Slurm/K8s/Run:ai), monitoring (DCGM, Prometheus) |
| **Security and identity** | LDAP/AD/SSO, RBAC, secrets, network segmentation, BlueField isolation |
| **Facility** | Racks, PDUs/busway, UPS, liquid cooling (CDUs), containment |

### Design considerations (checklist)
- **A non-blocking, rail-optimised compute fabric**, with one NIC per GPU for training clusters.
- **Homogeneous nodes** with the same GPU, driver, firmware and OS. Use configuration management to stop drift.
- **Failure domains:** spread services across racks and PDUs, and keep spares.
- **Topology-aware scheduling** so a job's GPUs stay close together.
- **Burn-in and acceptance testing** (DCGM diag level 3/4, NCCL all-reduce, HPL) before production.
- **Monitoring and telemetry** from day one, both IT and facility.
- **Power and cooling budget** per rack, and the growth path for the next generation.
- **Lifecycle:** firmware and driver upgrade process, support contracts, refresh cycle (3–5 years).

## 🎯 Traps
- "Add more GPUs to fix low GPU utilisation": wrong if the bottleneck is data or storage.
- Tensor parallelism across nodes over InfiniBand is a poor choice. Keep it inside NVLink.
- Inference clusters don't need training-grade fabric unless they run disaggregated or multi-node models.
- A login node is not a compute node.

## Check yourself
1. A 70B model at FP16 must be served at low latency. What is the minimum H100 80 GB configuration, and what alternative avoids splitting?
2. Which parallelism should stay inside the NVLink domain?
3. Name the four networks and the cluster node types.
4. A 64-node training job scales well up to 16 nodes, then plateaus. Name two likely causes.
5. What is a SuperPOD Scalable Unit for DGX B200?

<details><summary>Answers</summary>

1. **Two H100s with tensor parallelism**, because 140 GB of weights won't fit on one. Alternatives are a single **H200 (141 GB)** with FP8 quantization, or FP8 on a single H100 with a small KV cache.
2. **Tensor parallelism** (and expert parallelism for MoE).
3. Compute, storage, in-band and OOB networks. Node types: GPU compute nodes, head/management nodes, login nodes, plus storage servers.
4. Network bandwidth or oversubscription (all-reduce cost), a misconfigured NCCL or RDMA, a straggler node, or storage and data-loader limits.
5. **32 DGX nodes (256 GPUs)**, with the matching compute, storage and management network design.
</details>
