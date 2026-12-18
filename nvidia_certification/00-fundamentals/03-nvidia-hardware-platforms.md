# 03 · NVIDIA Hardware Platforms

> **Used by:** NCA-AIIO 1.6, 2.1, 2.2, 2.5 · NCA-APC 1 (rack-scale context) · NCP-AII (heavily)
> **Your notes:** [`../../DataCenterPower.md` §5](../../DataCenterPower.md) (DGX vs HGX vs MGX)

## Learning objectives
- Place every recent GPU architecture on a timeline and name its signature feature.
- Pick the right GPU class for a workload: frontier training, mainstream training, inference or edge.
- Explain DGX vs HGX vs MGX vs NVIDIA-Certified Systems.
- Describe a DGX node, a GB200 NVL72 rack and a DGX SuperPOD.
- Name the networking silicon: ConnectX, BlueField, Quantum, Spectrum, NVLink Switch.

---

## 1. GPU architecture timeline

| Year | Architecture | Data center flagship | Memory | NVLink per GPU | Signature feature |
|---|---|---|---|---|---|
| 2016 | Pascal | P100 | 16 GB HBM2 | 160 GB/s (NVLink 1) | First NVLink, first HBM |
| 2017 | **Volta** | V100 | 16/32 GB HBM2 | 300 GB/s | **First Tensor Cores** |
| 2018 | Turing | T4 (70 W inference) | 16 GB GDDR6 | — | INT8/INT4 inference, RT cores |
| 2020 | **Ampere** | **A100** (400 W SXM) | 40/80 GB HBM2e, ~2 TB/s | 600 GB/s (NVLink 3) | **TF32, BF16, MIG**, sparsity |
| 2022 | Ada Lovelace | L40S, L4 | 48 / 24 GB GDDR6 | — | FP8 on graphics/inference parts |
| 2022 | **Hopper** | **H100** (700 W SXM) | 80 GB HBM3, 3.35 TB/s | 900 GB/s (NVLink 4) | **FP8 + Transformer Engine**, confidential computing |
| 2024 | Hopper refresh | **H200** | **141 GB HBM3e, 4.8 TB/s** | 900 GB/s | Same compute as H100, much more memory |
| 2024 | **Blackwell** | **B200** (~1,000 W), **GB200** | 180–192 GB HBM3e, ~8 TB/s | **1.8 TB/s (NVLink 5)** | **Two dies as one GPU, FP4, NVL72 rack-scale** |
| 2025 | Blackwell Ultra | **B300 / GB300** | 288 GB HBM3e | 1.8 TB/s | More FP4 throughput and memory, for reasoning inference |
| 2026 | **Rubin** | Rubin GPU + **Vera** CPU (Vera Rubin NVL72) | HBM4 | 3.6 TB/s (NVLink 6) | Next generation, announced at CES 2026 |
| 2027–28 | Rubin Ultra → Feynman | (roadmap) | HBM4E | — | Kyber racks with far higher density per rack |

**Mnemonic for the order:** **P**lease **V**isit **T**he **A**I **H**ub **B**efore **R**ush hour → Pascal, Volta, Turing, Ampere, Hopper, Blackwell, Rubin.

🎯 **Exam favourites:** Volta = first Tensor Cores · Ampere = MIG + TF32/BF16 · Hopper = FP8 + Transformer Engine · Blackwell = FP4 + NVL72 + two-die design · H200 = H100 with more and faster memory.

---

## 2. GPUs by role

| Role | GPUs | Why |
|---|---|---|
| Frontier training, large-scale inference | **GB200/GB300 NVL72**, B200/B300 HGX | Largest NVLink domain and the most FLOPS and HBM |
| Mainstream training and fine-tuning | H100/H200 HGX, B200 | Mature, widely available |
| LLM inference (large models) | H200, B200, GB200 | HBM capacity and bandwidth |
| Inference, graphics, video, small models | **L40S**, **RTX PRO 6000 Blackwell Server Edition**, **L4** | Cheaper, PCIe, air-cooled, with video engines and RT cores |
| Virtual desktops and visualisation | L40S, L4, A16 | vGPU-friendly |
| Edge and robotics | **Jetson** (Orin, Thor), **IGX** | Low power, small, industrial grade |
| Desktop AI developer | **DGX Spark** (GB10), **DGX Station** (GB300) | Prototype locally, then deploy to the data center |

---

## 3. System packaging: DGX vs HGX vs MGX

| | **DGX** | **HGX** | **MGX** | **NVIDIA-Certified Systems** |
|---|---|---|---|---|
| What | A complete server or rack **built and supported by NVIDIA** | A **GPU baseboard** (e.g. 8× SXM GPUs + NVSwitch) sold to OEMs | A **modular reference architecture** for building many server variants | OEM servers that NVIDIA has **tested and certified** |
| Who builds it | NVIDIA | OEMs/ODMs (Dell, HPE, Supermicro, Lenovo …) and hyperscalers | OEMs/ODMs | OEMs |
| Customisation | None: a turnkey appliance | CPU, RAM, storage, NICs, cooling around the board | Mix-and-match compute, NVLink switch and power trays | Varies |
| Software | DGX OS + NVIDIA AI Enterprise + Base Command, with full-stack support | OEM's choice | OEM's choice | Validated for NVIDIA AI Enterprise |
| Analogy | Buying an Apple Mac | Buying a motherboard + GPU combo | A Lego standard for chassis | A "Works with Windows" badge |

**DGX** is the reference design. **DGX SuperPOD** is a turnkey cluster of DGX systems, and **DGX BasePOD** is a smaller reference architecture. **DGX Cloud** is DGX infrastructure rented through cloud partners.

---

## 4. Inside a DGX node (H100 / B200)

| Spec | **DGX H100** | **DGX B200** |
|---|---|---|
| GPUs | 8× H100 SXM 80 GB = **640 GB HBM3** | 8× B200 = **1,440 GB HBM3e** |
| GPU-to-GPU | 4× NVSwitch, 900 GB/s per GPU, 7.2 TB/s total | 2× NVSwitch, 1.8 TB/s per GPU, 14.4 TB/s total |
| AI compute | ~32 PFLOPS FP8 (sparse) | ~72 PFLOPS FP8 training, ~144 PFLOPS FP4 inference (sparse) |
| CPUs | 2× Intel Xeon Platinum 8480C (56 cores each) | 2× Intel Xeon Platinum 8570 |
| System memory | 2 TB | 2 TB (up to 4 TB) |
| Compute network | 8× single-port ConnectX-7, 400 Gb/s InfiniBand/Ethernet (**one NIC per GPU**) | 8× ConnectX-7 400 Gb/s (in OSFP cages) |
| Storage/in-band network | 2× dual-port ConnectX-7 | 2× BlueField-3 DPU |
| OOB management | 1 GbE BMC port | 1 GbE BMC port |
| Storage | 2× 1.92 TB NVMe (OS), 8× 3.84 TB NVMe (data cache) | 2× 1.9 TB NVMe (OS), 8× 3.84 TB NVMe |
| Max power | **~10.2 kW** | **~14.3 kW** |
| Size | 8U | 10U |
| Cooling | Air | Air |

🎯 Remember the pattern: **8 GPUs, NVSwitch all-to-all, 1 × 400G NIC per GPU for the compute fabric, separate NICs for storage and in-band traffic, a BMC for out-of-band management, and about 10–14 kW per box.** At 10.2 kW each, four DGX H100s fill a roughly 40 kW rack. That is why power density matters (→ [07](07-electrical-power-fundamentals.md)).

---

## 5. Rack-scale: GB200 NVL72

```mermaid
flowchart TB
  subgraph RACK["GB200 NVL72: one liquid-cooled rack that acts like one giant GPU"]
    CT["18 × 1U compute trays<br/>each = 2 GB200 superchips<br/>= 2 Grace CPU + 4 Blackwell GPU"]
    ST["9 × NVLink Switch trays<br/>(2 NVLink Switch chips each)"]
    BP["NVLink copper spine (cable cartridges)<br/>all 72 GPUs all-to-all, 130 TB/s"]
    PW["Power shelves + 48–54 V DC busbar"]
    LQ["Liquid manifolds → CDU"]
  end
  CT --- BP --- ST
```

| Fact | Value |
|---|---|
| GPUs / CPUs | **72 Blackwell GPUs + 36 Grace CPUs** (36 GB200 superchips) |
| Trays | **18 compute trays + 9 NVLink Switch trays** |
| NVLink domain | 72 GPUs, **130 TB/s** aggregate, 1.8 TB/s per GPU |
| HBM | ~13.5 TB HBM3e in total |
| Rack power | **~120–132 kW** |
| Cooling | **Direct liquid cooling** is mandatory. Most heat goes to liquid and the rest to air |
| Weight | ~1.36 tonnes (~3,000 lb), so check floor loading |
| Successors | **GB300 NVL72** (Blackwell Ultra, ~21 TB HBM3e), **Vera Rubin NVL72** (2026) |

> [!WARNING]
> **Correction to your `DataCenterPower.md`:** it says "36 compute trays, 1 Grace + 2 Blackwell per tray". The rack does contain 36 GB200 superchips, but they are packed **two per tray into 18 compute trays**, plus 9 NVLink Switch trays.

**Why rack-scale matters:** the NVLink domain grows from 8 GPUs to 72. Mixture-of-experts and large-model inference need all-to-all bandwidth, and NVLink is about 10× faster than the scale-out network.

---

## 6. DGX SuperPOD (cluster scale)

- It is built from **Scalable Units (SUs)**.
  - **DGX H100/B200 SuperPOD:** 1 SU = **32 DGX nodes = 256 GPUs**. You deploy several SUs (for example 4 SUs = 1,024 GPUs) and beyond.
  - **DGX GB200 SuperPOD:** 1 SU = **8 NVL72 racks = 576 GPUs**.
- It has four networks (→ [05](05-networking-for-ai.md#4-the-four-networks-of-an-ai-cluster)):
  - **Compute fabric:** InfiniBand NDR/XDR or Spectrum-X Ethernet, rail-optimised and non-blocking.
  - **Storage fabric.**
  - **In-band management.**
  - **Out-of-band management.**
- It also includes management/head nodes running **Base Command Manager / Mission Control**, a certified **high-performance storage** partner (DDN, VAST, WEKA, NetApp, Pure, IBM, Dell …), and NVIDIA deployment services.

---

## 7. Networking silicon (product names)

| Product family | What it is | Current generations |
|---|---|---|
| **ConnectX** | Network adapter (NIC / SmartNIC), InfiniBand or Ethernet | ConnectX-7 (400G), **ConnectX-8 SuperNIC (800G)**, ConnectX-9 (Rubin era) |
| **BlueField** | **DPU**: NIC + Arm cores + accelerators | **BlueField-3** (400G, 16 Arm cores), BlueField-4 (announced) |
| **Quantum** | **InfiniBand switches** | Quantum-2 (NDR 400G, 64 ports), **Quantum-X800** (XDR 800G, 144 ports) |
| **Spectrum** | **Ethernet switches** | Spectrum-4 (51.2 Tb/s), **Spectrum-X** (an AI Ethernet *platform*: Spectrum switch + SuperNIC), Spectrum-X Photonics (co-packaged optics) |
| **NVLink Switch** | Chip and tray for scale-up GPU fabric | NVLink 5 switch (NVL72), NVLink 6 (Rubin) |
| **LinkX** | Cables and transceivers | DAC (copper), AOC, optical transceivers |

---

## 8. How to pick hardware (quick decision guide)

```mermaid
flowchart TD
  Q1{Training or inference?}
  Q1 -->|Train a foundation model| T1[Many 8-GPU HGX/DGX nodes or NVL72 racks<br/>+ 400–800G InfiniBand/Spectrum-X per GPU<br/>+ parallel file system]
  Q1 -->|Fine-tune ≤ 70B| T2[1–4 × 8-GPU nodes, H100/H200/B200<br/>LoRA can use fewer GPUs]
  Q1 -->|Inference| Q2{Model size / latency?}
  Q2 -->|Large LLM, low latency| I1[H200 / B200 / GB200<br/>memory capacity + NVLink for tensor parallel]
  Q2 -->|Small or medium model, vision, video| I2[L40S / RTX PRO 6000 / L4<br/>PCIe, air-cooled, cost-efficient]
  Q2 -->|Edge, robot, factory| I3[Jetson / IGX]
```

## Check yourself
1. Which architecture introduced MIG, and which introduced FP8?
2. What is the difference between DGX and HGX?
3. How many compute trays and NVLink switch trays are in a GB200 NVL72?
4. A DGX H100 draws about 10.2 kW. Roughly how many fit in a 40 kW rack?
5. Which product line is NVIDIA's InfiniBand switch, and which is its Ethernet switch?

<details><summary>Answers</summary>

1. MIG came with **Ampere (A100)**. FP8 came with **Hopper (H100)**.
2. DGX is a complete NVIDIA-built and NVIDIA-supported system. HGX is a GPU baseboard that OEMs build their own servers around.
3. **18 compute trays and 9 NVLink Switch trays.**
4. **Three or four.** Four needs the full 40 kW plus margin, and many sites put two to three per rack in air-cooled rooms.
5. **Quantum** is InfiniBand. **Spectrum** is Ethernet. (Spectrum-X is the Ethernet AI platform.)
</details>

## References
- DGX H100 user guide, introduction: https://docs.nvidia.com/dgx/dgxh100-user-guide/introduction-to-dgxh100.html
- DGX B200: https://www.nvidia.com/en-us/data-center/dgx-b200/
- DGX GB200 user guide (hardware): https://docs.nvidia.com/dgx/dgxgb200-user-guide/hardware.html
- GB200 NVL72: https://www.nvidia.com/en-us/data-center/gb200-nvl72/
- DGX SuperPOD reference architecture (B200): https://docs.nvidia.com/dgx-superpod/reference-architecture-scalable-infrastructure-b200/latest/index.html
- MGX: https://www.nvidia.com/en-us/data-center/products/mgx/
