# D2-05 · DPUs in the Data Center

> **Exam:** NCA-AIIO · Domain 2 · Objective **2.10**
> **Deep dive first:** [F05 §8 DPUs and SuperNICs](../../00-fundamentals/05-networking-for-ai.md#8-dpus-and-supernics)
> **Official reading:** *Offloading and Isolating Data Center Workloads with NVIDIA BlueField DPU*

## What the exam wants
Explain **what a DPU is**, **what it offloads**, and the **benefits** (performance, efficiency, security and isolation) in a data center, plus how it differs from a NIC, SmartNIC and SuperNIC.

---

## The three pillars of computing
NVIDIA describes the modern data center as resting on three processors:

| Processor | Job |
|---|---|
| **CPU** | General-purpose computing, running applications |
| **GPU** | Accelerated computing (AI, graphics, HPC) |
| **DPU** | **Data-centric infrastructure**: moving, securing and processing data across the network and storage |

## What a DPU is
A **DPU (Data Processing Unit)** is a programmable system-on-chip on a network card that combines:
1. A **high-performance network interface** (ConnectX, 200–400 Gb/s on BlueField-3)
2. **Programmable Arm CPU cores** (16× Arm A78 on BlueField-3), running their own OS, so it is effectively a server on the NIC
3. **Hardware accelerators** for networking, storage, security (crypto, regex) and data processing

It is programmed through **NVIDIA DOCA**, the SDK and runtime services for BlueField, playing the role CUDA plays for GPUs.

```mermaid
flowchart LR
  subgraph Server
    CPU["Host CPU<br/>runs tenant apps only"]
    GPU[GPUs]
    subgraph DPU["BlueField DPU"]
      ARM[Arm cores + DOCA services]
      ACC[Accelerators:<br/>crypto, storage, packet processing]
      NIC[ConnectX network engine]
    end
  end
  CPU <-->|PCIe| DPU
  GPU <-->|PCIe / GPUDirect| DPU
  NIC <--> NET[(Data center network)]
```

## What it offloads (memorise the four buckets)
| Bucket | Examples |
|---|---|
| **Networking** | Virtual switching (**OVS**), overlays (VXLAN/Geneve), routing, load balancing, RDMA/RoCE, telemetry |
| **Storage** | **NVMe-over-Fabrics** initiator/target, **storage virtualisation and emulation** (the host sees a "local" NVMe that is really remote: SNAP), compression, deduplication, encryption at rest |
| **Security** | **Firewalls and micro-segmentation**, **IPsec/TLS** inline crypto, intrusion detection, **hardware root of trust / secure boot**, isolating infrastructure from the tenant |
| **Management and orchestration** | Running infrastructure agents, hypervisor and container networking (e.g. offloaded Kubernetes CNI), bare-metal provisioning, monitoring |

## Benefits
1. **Frees CPU cores.** Infrastructure tasks (networking, storage, security) can use a large share of server CPU cycles. Offloading returns those cores to applications, which lowers cost per workload.
2. **Better performance.** Hardware acceleration gives line-rate throughput with lower, more predictable latency.
3. **Security and isolation (zero trust).** Infrastructure control runs **on the DPU, separate from the host OS**. A compromised tenant or host cannot easily tamper with the firewall, networking or storage policy enforced on the DPU. This is ideal for multi-tenant clouds and bare-metal-as-a-service.
4. **Efficiency.** Less CPU and energy spent per unit of infrastructure work.
5. **Software-defined, hardware-accelerated** infrastructure: new services through DOCA without changing host software.
6. **Bare-metal cloud enablement:** the cloud provider's control plane runs on the DPU, so the tenant can get the whole host.

## DPU vs NIC vs SmartNIC vs SuperNIC
| | Basic NIC | SmartNIC | **DPU (BlueField)** | **SuperNIC** |
|---|---|---|---|---|
| Packet I/O | ✅ | ✅ | ✅ | ✅ |
| Fixed offloads (checksum, RDMA) | Some | ✅ | ✅ | ✅ |
| General-purpose programmable cores | ❌ | Limited | ✅ **Arm cores + OS** | Limited / not the focus |
| Infrastructure isolation from host | ❌ | ❌ | ✅ | ❌ |
| Optimised for | Connectivity | Specific offloads | **North-south infrastructure, storage and security** | **East-west GPU-to-GPU AI traffic** (Spectrum-X RoCE, adaptive routing) |

**Where DPUs appear in NVIDIA systems:** DGX B200 has 2× BlueField-3 for storage and in-band traffic. Spectrum-X uses BlueField-3 **SuperNICs** or ConnectX-8. BlueField-4 has been announced as the next generation.

## 🎯 Traps
- A DPU does **not** replace the GPU for AI math, or the CPU for running applications.
- The exam's favourite benefit is **security and isolation**, not just raw speed.
- The DPU is not just a NIC: it has **its own programmable Arm cores and OS**.
- DOCA is for DPUs, not GPUs. (CUDA is for GPUs.)

## Check yourself
1. Which of these is a primary purpose of a DPU?
   A) Train neural networks  B) Offload and accelerate networking, storage and security from the host CPU  C) Render graphics  D) Replace switches
2. Which NVIDIA SDK is used to program BlueField DPUs?
   A) CUDA  B) DOCA  C) NCCL  D) TensorRT
3. How does a DPU improve multi-tenant security?
4. What makes a DPU different from a SmartNIC?
5. What does BlueField storage emulation let a host do?

<details><summary>Answers</summary>

1. **B**.
2. **B**.
3. It runs infrastructure services (firewall, networking policy, storage access) on its own isolated Arm cores, separate from the host OS. Tenants can't tamper with them: an "air gap" between infrastructure and application domains, with a hardware root of trust.
4. A DPU has **general-purpose programmable Arm cores running a full OS** plus accelerators, so it can run entire infrastructure services and provide isolation. A SmartNIC offers fixed or limited offloads.
5. See remote, networked storage (NVMe-oF) as if it were a local NVMe drive, with the protocol work done on the DPU instead of the host CPU.
</details>

## References
- NVIDIA blog, *Offloading and isolating data center workloads with BlueField DPU*: https://developer.nvidia.com/blog/offloading-and-isolating-data-center-workloads-with-bluefield-dpu/
- BlueField: https://www.nvidia.com/en-us/networking/products/data-processing-unit/
- DOCA: https://developer.nvidia.com/networking/doca
