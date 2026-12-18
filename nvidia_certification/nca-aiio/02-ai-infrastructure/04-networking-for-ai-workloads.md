# D2-04 · Networking for AI Workloads

> **Exam:** NCA-AIIO · Domain 2 · Objectives **2.7, 2.8, 2.9**
> **Deep dive first:** [F05 Networking for AI](../../00-fundamentals/05-networking-for-ai.md). Read that first; this note is the exam layer.
> **Lab:** 🧪 [Lab 07 – Multi-GPU & NCCL](../../labs/lab-07-multi-gpu-nccl.md) (see NVLink vs PCIe bandwidth and NCCL transports)

## What the exam wants
- **2.7** Determine networking requirements for a workload (training vs inference, scale, bandwidth per GPU, latency, lossless operation).
- **2.8** Identify and describe data center networking protocols and concepts (Ethernet, IP, TCP/UDP, RDMA, RoCE, InfiniBand, PFC/ECN, ECMP, VLAN/VXLAN, leaf-spine).
- **2.9** Identify high-speed network options and their use cases (NVLink/NVSwitch, InfiniBand Quantum, Spectrum-X Ethernet, ConnectX/BlueField, GPUDirect).

---

## 2.7 · Requirements by workload

| Workload | Bandwidth per GPU | Latency sensitivity | Lossless? | Topology | Technology |
|---|---|---|---|---|---|
| Large-scale training | **400–800 Gb/s per GPU** (1 NIC per GPU) | Very high (tail latency) | **Yes** | Non-blocking, rail-optimised fat-tree | NVLink + **InfiniBand** or **Spectrum-X** |
| Fine-tuning (1–4 nodes) | 200–400 Gb/s per GPU | High | Yes | Small leaf-spine | NVLink + IB/RoCE |
| LLM inference, single node | Minimal east-west traffic | Moderate (user latency through the front end) | Not required | Standard front-end | NVLink inside the node; Ethernet front end |
| Multi-node / disaggregated inference | High (KV-cache transfer) | High | Preferably | Fast fabric | NVLink/NVL72, RDMA |
| Storage access | High aggregate | Moderate | Helps (RDMA) | Storage fabric | IB or Ethernet + GPUDirect Storage |
| Management | Low | Low | No | Separate OOB | 1 GbE |

**Rule of thumb:** a training cluster needs **four separate networks** (compute, storage, in-band, OOB), and the compute fabric should be **non-blocking (1:1)**, **lossless**, **RDMA-capable** and **rail-optimised**.

### Determining requirements: a question flow
```mermaid
flowchart TD
  A{Multi-node jobs?} -->|No| B[NVLink inside node + front-end Ethernet]
  A -->|Yes| C{Scale & performance priority?}
  C -->|Max performance, HPC skills| D[InfiniBand NDR/XDR + SHARP]
  C -->|Ethernet operations, multi-tenant cloud| E[Spectrum-X Ethernet RoCE<br/>+ SuperNICs]
  D --> F[1 NIC per GPU, rail-optimised, non-blocking]
  E --> F
  F --> G[Add storage fabric + in-band + OOB networks]
```

---

## 2.8 · Protocols and concepts: what you must define in one line

| Concept | One-line definition | Why it matters for AI |
|---|---|---|
| **Ethernet** | Standard LAN technology (802.3) | Front end everywhere; AI back end with RoCE / Spectrum-X |
| **TCP** | Reliable, ordered transport with congestion control | Too CPU-heavy and slow for GPU collectives |
| **UDP** | Connectionless datagram transport | Carries RoCE v2 |
| **RDMA** | Direct memory-to-memory transfer that bypasses the kernel and CPU | Low latency, high throughput, low CPU |
| **InfiniBand** | Lossless HPC fabric with a subnet manager and credit-based flow control | Gold-standard AI training fabric |
| **RoCE v2** | RDMA over UDP/IP Ethernet | RDMA on Ethernet. Needs a lossless configuration |
| **PFC** | Per-priority pause frames | Prevents drops for RoCE |
| **ECN / DCQCN** | Congestion marking and rate control | Avoids queues filling and PFC storms |
| **ECMP** | Hash flows over equal-cost paths | Can collide elephant flows, hence adaptive routing |
| **Adaptive routing** | Choose the least-congested path dynamically | Higher effective bandwidth for AI |
| **Leaf-spine** | Two-tier Clos; every leaf connects to every spine | Predictable hops, easy to scale |
| **Oversubscription** | Downlink vs uplink bandwidth ratio | AI compute fabric should be 1:1 |
| **Rail-optimised** | GPU *n* of every node goes to leaf *n* | One-hop GPU-to-GPU between nodes |
| **VLAN / VXLAN** | Layer-2 segmentation / overlay segmentation | Multi-tenancy |
| **MTU / jumbo frames** | Max frame size (9,000 bytes for jumbo) | Efficiency |
| **SHARP** | In-network reduction | Faster all-reduce |
| **GPUDirect RDMA** | NIC reads and writes GPU memory directly | Removes host memory copies |
| **NCCL** | NVIDIA collective library | Uses the best transport: NVLink, PCIe, IB or RoCE |

---

## 2.9 · High-speed network options and use cases

| Option | Layer | Speed | Use case |
|---|---|---|---|
| **NVLink + NVSwitch** | Scale-up, GPU ↔ GPU | 900 GB/s (H100) / **1.8 TB/s** (Blackwell) per GPU | Tensor and expert parallelism inside a node or **NVL72** rack |
| **NVLink-C2C** | CPU ↔ GPU | 900 GB/s, coherent | Grace Hopper / Grace Blackwell superchips |
| **PCIe Gen5/Gen6** | Host ↔ device | ~64 / ~128 GB/s each way (x16) | Attaching GPUs, NICs, NVMe |
| **InfiniBand: Quantum-2 (NDR 400G), Quantum-X800 (XDR 800G)** | Scale-out | 400 / 800 Gb/s per port | Large training clusters, HPC, DGX SuperPOD |
| **Spectrum-X Ethernet** (Spectrum-4/X800 switches + BlueField-3/ConnectX-8 SuperNICs) | Scale-out | 400 / 800 Gb/s | AI clouds, multi-tenant AI factories, Ethernet-standard sites |
| **ConnectX-7 / ConnectX-8** | NIC / SuperNIC | 400 / 800 Gb/s | One per GPU for the compute fabric |
| **BlueField-3 DPU** | Smart infrastructure NIC | 400 Gb/s | North-south, storage, security offload (→ [D2-05](05-dpu.md)) |
| **Standard Ethernet (25–400G)** | Front end / storage | Varies | User access, management, storage |
| **1 GbE OOB** | Management | 1 Gb/s | BMC, switches, PDUs |

### InfiniBand vs Spectrum-X: the decision
| Choose **InfiniBand** when | Choose **Spectrum-X Ethernet** when |
|---|---|
| You want maximum performance and lowest latency for large training | You need Ethernet operations, tooling and skills |
| It's a dedicated HPC/AI supercomputer | It's a multi-tenant AI cloud or an enterprise standardised on Ethernet |
| You want SHARP in-network computing and a mature HPC ecosystem | You need integration with existing Ethernet and IP infrastructure |

Both are NVIDIA end-to-end solutions, and both use RDMA, adaptive routing and congestion control.

## 🎯 Traps
- **Bits vs bytes:** 400 Gb/s = 50 GB/s. NVLink is quoted in GB/s (bytes) and network links in Gb/s (bits).
- "RoCE works out of the box on any Ethernet" is false. It needs **PFC/ECN** (lossless) configuration, or Spectrum-X.
- "InfiniBand runs over IP" is false. It has its own stack (IPoIB exists for compatibility).
- **NVLink is not a network for connecting racks** (the NVLink Switch System spans a rack such as NVL72). Scale-out between racks uses InfiniBand or Ethernet.
- Management (OOB) traffic should **never** share the compute fabric.

## Check yourself
1. Which technology provides the highest-bandwidth GPU-to-GPU communication inside a DGX?
   A) InfiniBand  B) PCIe  C) NVLink/NVSwitch  D) 100GbE
2. Which two mechanisms make Ethernet suitable for RoCE?
3. In a rail-optimised fabric, what does a "rail" mean?
4. What is the main benefit of RDMA?
   A) Encrypts traffic  B) Bypasses CPU and kernel for direct memory access  C) Compresses packets  D) Replaces switches
5. A cloud provider wants multi-tenant AI clusters using Ethernet tooling with near-InfiniBand performance. Which NVIDIA solution?
6. How much data per second is 800 Gb/s in bytes?

<details><summary>Answers</summary>

1. **C**.
2. **PFC** (Priority Flow Control) and **ECN** (with DCQCN congestion control). Spectrum-X adds adaptive routing.
3. The set of same-index GPUs/NICs across all nodes, all connected to the same leaf switch (e.g. every node's GPU 0 → leaf 0).
4. **B**.
5. **Spectrum-X** (Spectrum switches + BlueField-3/ConnectX-8 SuperNICs).
6. **100 GB/s**.
</details>
