# 05 · Networking for AI

> **Used by:** NCA-AIIO 2.7, 2.8, 2.9, 2.10 · NCP-AIN (entire exam) · NCP-AII
> **Lab:** 🧪 [Lab 07 – Multi-GPU & NCCL](../labs/lab-07-multi-gpu-nccl.md)

## Learning objectives
- Explain bandwidth, latency, jitter and why **tail latency** decides AI job speed.
- Explain scale-up (NVLink) vs scale-out (InfiniBand/Ethernet) vs scale-across.
- Name the four networks of an AI cluster and what travels on each.
- Compare **InfiniBand, RoCE and Spectrum-X**, and explain RDMA, PFC, ECN and adaptive routing.
- Describe leaf-spine, fat-tree and **rail-optimised** topologies and the meaning of oversubscription.
- Connect parallelism strategies (data, tensor, pipeline, expert) to their network traffic.
- Explain what a DPU and a SuperNIC do.

---

## 1. Networking basics (refresher)

| Concept | Meaning | AI relevance |
|---|---|---|
| **Bit vs byte** | Network speeds are in **bits** (Gb/s); memory and storage in **bytes** (GB/s). 8 bits = 1 byte | 400 Gb/s ≈ **50 GB/s** |
| **Bandwidth** | Data per second (pipe width) | Large gradient exchanges |
| **Latency** | Time for one message to arrive | Small, frequent sync messages |
| **Jitter / tail latency** | Variation, especially the slowest 1% (p99) | A **synchronous collective waits for the slowest GPU**, so the tail decides job time |
| **Throughput vs goodput** | Raw bits vs useful bits after retransmits and overhead | Packet loss destroys goodput |
| **MTU** | Maximum frame size. 1,500 bytes is standard; **jumbo = 9,000** | Bigger frames mean fewer packets and less CPU. IB MTU is 4 KB |

### Layers (TCP/IP view)
| Layer | Examples |
|---|---|
| Application | HTTP, gRPC, NCCL, NFS, S3 |
| Transport | **TCP** (reliable, ordered, congestion control, CPU-heavy), **UDP** (connectionless, lightweight; RoCE v2 rides on it) |
| Network | **IP**, routing, **BGP** (common in leaf-spine fabrics), ECMP |
| Link | **Ethernet**, **InfiniBand** link layer, VLAN (802.1Q), LLDP |
| Physical | Copper (DAC), optics (AOC, transceivers), fibre |

**Multi-tenancy tools:** a **VLAN** gives layer-2 isolation (4,094 IDs). **VXLAN/EVPN** is an overlay that gives millions of isolated segments over a routed fabric, and is common in clouds. Within InfiniBand, isolation uses **partition keys (PKeys)**.

---

## 2. What makes AI networking different

Traditional data center traffic is **north-south** (users to servers), with many small, independent flows. TCP and a little packet loss are fine for it.

AI training traffic is **east-west** (GPU ↔ GPU):
- **Elephant flows:** a few huge, long-lived flows (gradient synchronisation) rather than millions of small ones.
- **Synchronous and bursty:** every GPU computes, then they all communicate at once (all-reduce), then compute again.
- **Tail sensitivity:** the job runs at the speed of the **slowest link**. One congested port slows thousands of GPUs.
- **Loss intolerance:** a dropped packet causes retransmission and stalls the collective, so the fabric must be **lossless** or close to it.
- **Low entropy:** few flows means classic ECMP hashing can pile several elephants onto one link. **Adaptive routing** solves this.

The metric that matters is **job completion time (JCT)**, not average link throughput.

---

## 3. Scale-up, scale-out, scale-across

```mermaid
flowchart LR
  subgraph SU["Scale-UP: inside a node or NVL rack"]
    G1[GPU]---NVS((NVSwitch))---G2[GPU]
    G3[GPU]---NVS---G4[GPU]
  end
  subgraph SO["Scale-OUT: between nodes in a cluster"]
    N1[Node]---LF((Leaf))---N2[Node]
    LF---SP((Spine))
  end
  subgraph SA["Scale-ACROSS: between data centers"]
    DC1[AI factory A]===DC2[AI factory B]
  end
  SU -->|ConnectX / SuperNIC| SO -->|long-haul| SA
```

| | Scale-up | Scale-out | Scale-across |
|---|---|---|---|
| Technology | **NVLink + NVSwitch**, NVLink-C2C | **InfiniBand** (Quantum) or **Ethernet** (Spectrum-X) with RDMA | Long-distance Ethernet (e.g. Spectrum-XGS) |
| Domain | 8 GPUs (HGX) → 72 GPUs (NVL72) | Thousands to 100,000+ GPUs | Multiple sites |
| Bandwidth per GPU | **900 GB/s (H100) – 1.8 TB/s (Blackwell)** | 400–800 Gb/s (**50–100 GB/s**) | Lower |
| Use | Tensor and expert parallelism | Data and pipeline parallelism | Very large distributed training |

🎯 NVLink is about **10–20× more bandwidth per GPU** than the scale-out NIC. That gap is the reason for "keep tensor parallelism inside the NVLink domain".

---

## 4. The four networks of an AI cluster

| Network | Also called | Carries | Technology | Notes |
|---|---|---|---|---|
| **Compute (east-west)** | Back-end, GPU fabric | GPU-to-GPU collectives (NCCL), RDMA | **InfiniBand NDR/XDR** or **Spectrum-X Ethernet (RoCE)**, 400–800G, **1 NIC per GPU** | Non-blocking, rail-optimised, separate from everything else |
| **Storage** | — | Dataset reads, checkpoint writes | InfiniBand or Ethernet (RDMA, NFS over RDMA, GPUDirect Storage) | High throughput. Sometimes merged with in-band |
| **In-band management** | Front-end, north-south | SSH, Kubernetes/Slurm control, user and API access, image pulls, internet | Ethernet (100–400G) | Through the host OS and CPU or a DPU |
| **Out-of-band (OOB) management** | BMC network | **BMC/IPMI/Redfish**: power on/off, console, firmware, sensors. Also switch and PDU management ports | 1 GbE Ethernet, physically separate | **Works even when the host OS is dead.** Isolate it for security (→ [11](11-operations-and-monitoring.md)) |

```mermaid
flowchart TB
  U[Users / Internet] --> FE[In-band / front-end Ethernet]
  FE --> N1[GPU node 1]
  FE --> N2[GPU node 2]
  N1 <-->|8 × 400G per node| CF[Compute fabric<br/>InfiniBand or Spectrum-X]
  N2 <--> CF
  N1 <--> SF[Storage fabric] <--> ST[(Parallel storage)]
  N2 <--> SF
  OOB[OOB 1GbE management] -.-> N1
  OOB -.-> N2
  OOB -.-> SW[Switches, PDUs, CDUs]
```

🎯 A typical exam scenario: "Which network do you use to power-cycle a hung node?" The answer is **out-of-band (BMC)**.

---

## 5. RDMA, InfiniBand and RoCE

### RDMA (Remote Direct Memory Access)
RDMA lets one machine read or write another machine's memory **directly, bypassing the OS kernel and the remote CPU**. It needs **zero copies**. The NIC handles the transport in hardware.
- The result is **microsecond latency**, line-rate throughput and **near-zero CPU usage**.
- **GPUDirect RDMA** goes further: the NIC reads and writes **GPU memory** directly, without bouncing through host RAM.

```mermaid
flowchart LR
  subgraph TCP["Traditional TCP"]
    A1[App buffer] --> K1[Kernel/TCP stack] --> N1[NIC] --> N2[NIC] --> K2[Kernel] --> A2[App buffer]
  end
  subgraph RDMA["RDMA + GPUDirect"]
    G1[GPU memory] --> R1[RDMA NIC] --> R2[RDMA NIC] --> G2[GPU memory]
  end
```

### InfiniBand vs RoCE vs Spectrum-X

| | **InfiniBand (IB)** | **RoCE v2** (RDMA over Converged Ethernet) | **Spectrum-X** |
|---|---|---|---|
| What | A purpose-built HPC/AI fabric with its own link, network and transport layers | RDMA transport carried in **UDP/IP** over Ethernet (v1 was layer-2 only and not routable) | NVIDIA's **AI-optimised Ethernet platform**: Spectrum-4/X switches + BlueField-3/ConnectX-8 **SuperNICs** + software |
| Lossless? | **Natively**: credit-based link-level flow control means no drops | **Configured**: needs **PFC** (Priority Flow Control) + **ECN** + DCQCN congestion control | Lossless RoCE plus **adaptive routing** and **congestion control** tuned end to end |
| Management | **Subnet Manager** (e.g. UFM/OpenSM) computes routes centrally | Standard Ethernet/IP: BGP, LLDP, existing tools | Ethernet tooling + NVIDIA NetQ/Cumulus |
| Special features | **SHARP** (in-network reductions), adaptive routing, very low latency | Works in existing Ethernet ecosystems | Packet spraying with adaptive routing, telemetry, multi-tenant performance isolation |
| Strength | **Best raw performance and lowest latency**. The gold standard for large training | Familiar Ethernet skills and multi-vendor | Ethernet economics with near-IB performance for AI clouds |
| Speeds | NDR 400G, **XDR 800G** | 100/200/400/800G | 400/800G (1.6T next) |
| Typical buyer | Supercomputers, AI labs, DGX SuperPOD | Enterprises, clouds | Hyperscalers, AI clouds, enterprise AI factories |

**InfiniBand speed generations:** SDR 10 → DDR 20 → QDR 40 → FDR 56 → **EDR 100 → HDR 200 → NDR 400 → XDR 800** Gb/s.
Mnemonic: "**S**ome **D**ogs **Q**uietly **F**etch **E**very **H**ot **N**ew **X**mas present."

### Making Ethernet lossless
- **PFC (802.1Qbb):** a switch sends PAUSE for a specific traffic class when its buffer fills. It prevents drops, but if misconfigured it can cause head-of-line blocking or **PFC storms and deadlock**.
- **ECN (Explicit Congestion Notification):** the switch *marks* packets instead of dropping them, and the receiver tells the sender to slow down.
- **DCQCN:** the congestion-control algorithm for RoCE that combines ECN with rate reduction.
- **ECMP:** spreads flows over equal-cost paths by hashing headers. With few elephant flows, collisions are likely.
- **Adaptive routing:** the switch picks the least-congested path per packet or flowlet. The receiving NIC reorders packets (Spectrum-X, InfiniBand).

### SHARP (Scalable Hierarchical Aggregation and Reduction Protocol)
InfiniBand switches **perform the reduction math in the network** (summing gradients as data passes through). This roughly halves the data each GPU must send for an all-reduce and lowers latency. It is supported by Quantum switches and NVLink Switch (NVLS).

---

## 6. NVLink, PCIe and GPUDirect

| Interconnect | Connects | Bandwidth (approximate) |
|---|---|---|
| **PCIe Gen4 x16** | CPU ↔ GPU/NIC | ~32 GB/s each way |
| **PCIe Gen5 x16** | CPU ↔ GPU/NIC | **~64 GB/s each way (~128 bidirectional)** |
| **PCIe Gen6 x16** | CPU ↔ GPU/NIC (Blackwell/ConnectX-8 era) | ~128 GB/s each way |
| **NVLink 3** (A100) | GPU ↔ GPU | 600 GB/s per GPU |
| **NVLink 4** (H100) | GPU ↔ GPU | **900 GB/s** per GPU (18 links) |
| **NVLink 5** (Blackwell) | GPU ↔ GPU | **1.8 TB/s** per GPU |
| **NVLink 6** (Rubin) | GPU ↔ GPU | 3.6 TB/s per GPU |
| **NVLink-C2C** | Grace CPU ↔ GPU | 900 GB/s, cache-coherent |

- **NVSwitch** is a switch chip that connects every GPU to every other at full NVLink speed (all-to-all, non-blocking). An HGX H100 has 4, and an NVL72 has 18 across its 9 switch trays.
- **GPUDirect family** (part of Magnum IO):
  - **GPUDirect P2P:** GPU ↔ GPU in the same node over NVLink or PCIe, with no host-memory bounce.
  - **GPUDirect RDMA:** NIC ↔ GPU memory directly, across nodes.
  - **GPUDirect Storage (GDS):** storage (NVMe, or NVMe-oF/parallel FS) ↔ GPU memory directly, bypassing the CPU bounce buffer.
- **PCIe topology matters.** The best case is a GPU and its NIC behind the **same PCIe switch**. `nvidia-smi topo -m` shows this with codes such as `NV#`, `PIX`, `PXB`, `PHB`, `NODE` and `SYS` (you'll see them in Lab 07).

---

## 7. Parallelism — why the network matters

| Strategy | What is split | Traffic pattern | Where to place it |
|---|---|---|---|
| **Data parallel (DP / DDP)** | Each GPU holds a full model copy and gets different data | **All-reduce** of gradients every step | Across nodes (scale-out) |
| **FSDP / ZeRO** | Shards parameters, gradients and optimizer state across GPUs | All-gather + reduce-scatter | Across nodes |
| **Tensor parallel (TP)** | Each layer's matrices are split across GPUs | All-reduce **inside every layer**: very frequent and latency-critical | **Inside the NVLink domain** |
| **Pipeline parallel (PP)** | Different layers on different GPUs | Point-to-point activations between stages | Across nodes |
| **Expert parallel (EP)** | MoE experts on different GPUs | **All-to-all** token routing | NVLink domain (this is why NVL72 matters) |
| **Sequence / context parallel** | Long sequences split across GPUs | All-gather / ring attention | NVLink or fast fabric |

### Collectives (what NCCL does)
- **All-reduce:** every GPU ends up with the sum of all GPUs' data. This is gradient synchronisation.
- **All-gather:** every GPU ends up with everyone's pieces.
- **Reduce-scatter:** sum, then each GPU keeps one slice. All-reduce = reduce-scatter + all-gather.
- **Broadcast:** one GPU sends to all.
- **All-to-all:** every GPU sends a distinct chunk to every other GPU (MoE).
- **Algorithms:** **ring** (bandwidth-optimal) and **tree** (latency-optimal at scale). NCCL picks automatically.
- **Bus bandwidth (busbw)** is how nccl-tests report fabric efficiency, independent of GPU count.

---

## 8. DPUs and SuperNICs

| | **NIC** | **SmartNIC** | **DPU** (e.g. BlueField-3) | **SuperNIC** (BlueField-3 SuperNIC, ConnectX-8) |
|---|---|---|---|---|
| What | Moves packets | NIC + some fixed offloads | **NIC + programmable Arm cores + hardware accelerators**, essentially a computer on the NIC | A NIC optimised for **east-west GPU traffic** in AI fabrics |
| Focus | Connectivity | Specific offloads (checksums, RDMA) | **Infrastructure offload and isolation** (north-south, storage, security) | High-throughput, low-jitter RoCE for GPUs, with adaptive routing and congestion control |
| Runs | — | — | Its own OS. **DOCA** services (OVS, firewall, storage emulation, telemetry) | — |

**What a DPU offloads from the host CPU:**
- **Networking:** virtual switching (OVS), overlay networks (VXLAN), load balancing, RDMA.
- **Storage:** NVMe-over-Fabrics, **storage emulation (SNAP)**, compression, encryption.
- **Security:** firewall, IPsec/TLS, micro-segmentation, **hardware root of trust**, and a **zero-trust boundary separating infrastructure from the tenant**.
- **Management and telemetry:** monitoring without using host cores.

**Why it matters:** in cloud servers, infrastructure software can use 20–30% of CPU cores. A DPU returns those cores to applications, improves security (the tenant cannot tamper with infrastructure software running on the DPU), and gives predictable performance. This is the main topic of AIIO objective 2.10 → [AIIO DPU note](../nca-aiio/02-ai-infrastructure/05-dpu.md).

---

## 9. Topologies

### Leaf-spine (Clos)
- Every **leaf** (top-of-rack or end-of-row) switch connects to every **spine** switch.
- Any two servers are at most **leaf → spine → leaf**, which is 3 switch hops and predictable.
- **ECMP** spreads traffic over the spines. Scale by adding spines (bandwidth) or leaves (ports), and add a super-spine tier for very large fabrics.

### Fat-tree
- A multi-tier Clos where bandwidth does not shrink toward the top. When uplinks equal downlinks it is **non-blocking (1:1)**.
- **Oversubscription** is the ratio of downlink to uplink bandwidth at a switch. Front-end networks often run **3:1**, but **AI compute fabrics must be 1:1 (non-blocking)**.

### Rail-optimised (NVIDIA's AI design)
```mermaid
flowchart TB
  subgraph Leafs
    L0[Leaf rail 0]
    L1[Leaf rail 1]
    L7[Leaf rail 7]
  end
  subgraph Node A
    A0[GPU0/NIC0]
    A1[GPU1/NIC1]
    A7[GPU7/NIC7]
  end
  subgraph Node B
    B0[GPU0/NIC0]
    B1[GPU1/NIC1]
    B7[GPU7/NIC7]
  end
  A0 --> L0
  B0 --> L0
  A1 --> L1
  B1 --> L1
  A7 --> L7
  B7 --> L7
```
- **GPU *n* of every node connects to leaf (rail) *n*.** GPU 0 on every node goes to leaf 0, and so on.
- NCCL arranges communication so that most traffic between nodes goes **GPU *n* ↔ GPU *n***, which is **one switch hop**. Traffic between rails moves over NVLink inside the node first.
- The benefits are fewer hops, less congestion and better all-reduce performance.

---

## 10. Physical layer: cables, optics, speeds

| Medium | Reach | Use |
|---|---|---|
| **DAC** (direct-attach copper) | ≤ 2–3 m at 400G+ | In-rack: cheapest, lowest power, no optics |
| **ACC/AEC** (active copper) | ~3–7 m | Rack to adjacent rack |
| **AOC** (active optical cable) | up to ~100 m | Fixed-length optics |
| **Transceivers + fibre** | MMF ~50–100 m, **SMF** up to km | Leaf ↔ spine and long runs |
| **Co-packaged optics (CPO)** | — | Optics inside the switch package. Saves power (Quantum-X / Spectrum-X Photonics) |

- **Form factors:** QSFP56/112, **OSFP** (DGX/ConnectX-7 at 400G and 800G), QSFP-DD.
- **Lanes:** 400G is typically 4 × 100G (PAM4 SerDes), and 800G is 8 × 100G or 4 × 200G.
- **Breakout:** one 800G switch port can serve two 400G NICs.
- Optics are a large share of cluster power and cost, and dirty or unseated connectors are a top cause of link flaps. Inspect, clean and reseat them.

---

## 11. Protocol cheat list (AIIO 2.8)

| Protocol / concept | One line |
|---|---|
| Ethernet | The ubiquitous layer-2 network standard (IEEE 802.3) |
| IP / TCP / UDP | Routing; reliable stream; lightweight datagram |
| **RDMA** | Direct memory access over the network, bypassing the kernel and remote CPU |
| **InfiniBand** | Lossless, low-latency HPC/AI fabric with credit-based flow control and a subnet manager |
| **RoCE v2** | RDMA over UDP/IP Ethernet. Routable. Needs lossless configuration |
| **PFC / ECN / DCQCN** | Lossless Ethernet: pause per priority; mark instead of drop; congestion control |
| **ECMP / adaptive routing** | Hash-based multipath; dynamic least-congested path |
| **BGP** | Routing protocol used to build leaf-spine underlays |
| **VLAN / VXLAN / EVPN** | Layer-2 segmentation; overlay; control plane for overlays |
| **LACP / MLAG** | Link aggregation; multi-chassis redundancy for front-end/server links |
| **NVMe-oF** | NVMe storage protocol over RDMA or TCP fabrics |
| **SHARP** | In-network reduction for collectives |
| **IPMI / Redfish** | OOB server management protocols (→ [11](11-operations-and-monitoring.md)) |

## Check yourself
1. Why do AI training fabrics need to be lossless when web traffic doesn't?
2. What does RoCE v2 need from the Ethernet fabric that InfiniBand provides natively?
3. In a rail-optimised design, which leaf does GPU 3 of node 17 connect to, and why?
4. Where should tensor parallelism run, and why?
5. Give three things a BlueField DPU offloads from the host CPU.

<details><summary>Answers</summary>

1. Collectives are synchronous, so one dropped packet stalls every GPU while it is retransmitted. Tail latency decides job completion time.
2. Lossless behaviour: **PFC + ECN (DCQCN)** congestion control. InfiniBand has credit-based flow control built in.
3. **Leaf / rail 3.** All GPU 3s share a rail, so traffic from GPU 3 to GPU 3 is one switch hop.
4. **Inside the NVLink domain** (one node or one NVL72 rack). TP does an all-reduce in every layer and needs NVLink's bandwidth and latency.
5. Virtual switching / OVS, storage (NVMe-oF, SNAP emulation), security (firewall, IPsec/TLS, isolation, root of trust) and telemetry.
</details>

## References
- NVIDIA blog, *Accelerating IO in the modern data center: network IO*: https://developer.nvidia.com/blog/accelerating-io-in-the-modern-data-center-network-io/
- NVIDIA blog, *Offloading and isolating data center workloads with BlueField DPU*: https://developer.nvidia.com/blog/offloading-and-isolating-data-center-workloads-with-bluefield-dpu/
- NVLink & NVSwitch: https://www.nvidia.com/en-us/data-center/nvlink/
- Spectrum-X: https://www.nvidia.com/en-us/networking/spectrumx/
- InfiniBand: https://www.nvidia.com/en-us/networking/products/infiniband/
- NCCL documentation: https://docs.nvidia.com/deeplearning/nccl/user-guide/docs/
