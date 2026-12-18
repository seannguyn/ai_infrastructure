# Glossary

Alphabetical list of the acronyms and terms used across all notes. **(A)** = AIIO focus, **(P)** = APC focus.

| Term | Meaning |
|---|---|
| **A/B feeds** (P) | Two independent power paths to dual-corded equipment |
| **AHJ** (P) | Authority Having Jurisdiction: the inspector or official who enforces codes |
| **All-reduce** (A) | Collective where every GPU gets the sum of every GPU's data, used for gradient sync |
| **AOC / DAC** | Active optical cable / direct-attach copper cable |
| **ARP** (P) | Alarm Response Procedure |
| **ATS** (P) | Automatic Transfer Switch: utility ↔ generator |
| **BACnet / Modbus** (P) | Building-automation and industrial protocols used by BMS gear |
| **BBU** | Battery Backup Unit, inside a rack power shelf |
| **BCM** (A) | NVIDIA Base Command Manager: cluster provisioning and management |
| **BESS** (P) | Battery Energy Storage System |
| **BF16** (A) | bfloat16: 16-bit float with FP32's range, the default for training |
| **BlueField** (A) | NVIDIA DPU family |
| **BMC** (A/P) | Baseboard Management Controller: out-of-band server management chip |
| **BMS** (P) | Building Management System: mechanical and HVAC monitoring and control |
| **BTU/h** (P) | British Thermal Units per hour. 1 kW = 3,412 BTU/h |
| **busbw / algbw** (A) | NCCL test metrics: bus bandwidth (comparable across GPU counts) and algorithm bandwidth |
| **Busway** (P) | Overhead busbar power distribution with plug-in tap-off boxes |
| **CAB** | Change Advisory Board |
| **CAC / HAC** (P) | Cold-aisle / hot-aisle containment |
| **CDU** (P) | Coolant Distribution Unit: separates the TCS from the FWS, pumps, filters and controls coolant |
| **CFM** (P) | Cubic feet per minute (airflow) |
| **Checkpoint** (A) | Saved training state used to resume after a failure |
| **CMMS** (P) | Computerized Maintenance Management System: work orders, PM schedules |
| **ConnectX** (A) | NVIDIA NIC / SuperNIC family |
| **CRAC / CRAH** (P) | Computer Room Air Conditioner (DX refrigerant) / Air Handler (chilled water) |
| **CUDA** (A) | NVIDIA's parallel computing platform and programming model (2006) |
| **CUDA-X** (A) | NVIDIA's family of CUDA-accelerated libraries |
| **cuDNN / cuBLAS** (A) | Deep learning primitives / dense linear algebra libraries |
| **Cx / CxA** (P) | Commissioning / commissioning agent |
| **DCGM** (A) | Data Center GPU Manager: GPU health, diagnostics, telemetry |
| **DCIM** (P) | Data Center Infrastructure Management |
| **DCQCN** (A) | Congestion control for RoCE |
| **Design authority / EOR** (P) | Engineer of Record: the party who may approve design changes |
| **Dew point** (P) | Temperature below which moisture condenses on surfaces |
| **DGX / HGX / MGX** (A) | NVIDIA turnkey system / OEM GPU baseboard / modular server reference architecture |
| **DLC** (P) | Direct Liquid Cooling (cold plates) |
| **DOCA** (A) | SDK and services for BlueField / ConnectX |
| **DPU** (A) | Data Processing Unit: NIC + Arm cores + accelerators for infrastructure offload |
| **DPS** | NVIDIA Dynamic Power Software |
| **DSX** (P) | NVIDIA reference designs for AI factory facilities |
| **Dynamo** (A) | NVIDIA distributed inference framework (disaggregated prefill/decode) |
| **ECC** (A) | Error-Correcting Code memory. Reports single-bit (corrected) and double-bit (uncorrected) errors |
| **ECMP** (A) | Equal-Cost Multi-Path routing |
| **ECN / PFC** (A) | Explicit Congestion Notification / Priority Flow Control (lossless Ethernet) |
| **EHS** (P) | Environment, Health & Safety |
| **EOP** (P) | Emergency Operating Procedure |
| **EPMS** (P) | Electrical Power Monitoring System |
| **Fabric Manager** (A) | Service that manages NVSwitch on HGX/DGX |
| **FAT / FWT** (P) | Factory Acceptance / Witness Test |
| **FP8 / FP4** (A) | 8-bit / 4-bit floating point (Hopper / Blackwell) |
| **FPT** (P) | Functional Performance Test (commissioning level 4) |
| **FSDP / ZeRO** (A) | Sharded data parallelism |
| **FWS / TCS** (P) | Facility Water System (primary loop) / Technology Cooling System (secondary loop) |
| **GDS** (A) | GPUDirect Storage |
| **GEMM** (A) | General Matrix Multiply, the core DL operation |
| **GPU Operator** (A) | Kubernetes operator that automates the NVIDIA GPU software stack |
| **GRES** (A) | Slurm Generic RESource, e.g. `gpu:8` |
| **HBM** (A) | High Bandwidth Memory (stacked DRAM on GPU packages) |
| **IB** (A) | InfiniBand |
| **IPMI / Redfish** (A) | Legacy / modern RESTful out-of-band management protocols |
| **IST** (P) | Integrated Systems Test (commissioning level 5) |
| **ITL / TPOT / TTFT** (A) | Inter-token latency / time per output token / time to first token |
| **KV cache** (A) | Stored attention keys and values during LLM decoding |
| **L2L / L2A** (P) | Liquid-to-liquid / liquid-to-air (CDU types) |
| **Leaf-spine** (A) | Two-tier Clos network topology |
| **LOTO** (P) | Lockout/Tagout: control of hazardous energy (OSHA 1910.147) |
| **LoRA / PEFT** (A) | Low-rank adaptation / parameter-efficient fine-tuning |
| **Magnum IO** (A) | NVIDIA I/O stack: GPUDirect, NCCL, NVSHMEM, SHARP |
| **MFU** (A) | Model FLOPs Utilisation |
| **MIG** (A) | Multi-Instance GPU: hardware partitioning into up to 7 isolated instances |
| **Mission Control** (A/P) | NVIDIA AI factory operations software (BCM + Run:ai + telemetry + facility integration) |
| **MoE** (A) | Mixture of Experts |
| **MOP** (P) | Method of Procedure: step-by-step plan for a specific change or maintenance event |
| **MPS** (A) | CUDA Multi-Process Service: concurrent kernels from several processes on one GPU |
| **N / N+1 / 2N** (P) | Redundancy levels |
| **NCCL** (A) | NVIDIA Collective Communications Library |
| **NDR / XDR** (A) | InfiniBand 400 Gb/s / 800 Gb/s |
| **NeMo** (A) | NVIDIA framework and microservices for building and customising generative AI |
| **NFPA 70E** (P) | US standard for electrical safety in the workplace (arc flash) |
| **NGC** (A) | NVIDIA GPU Cloud catalog of containers, models, Helm charts |
| **NIM** (A) | NVIDIA Inference Microservice: packaged, optimised model container with a standard API |
| **NVAIE** (A) | NVIDIA AI Enterprise (licensed software suite) |
| **NVL72** (A/P) | Rack-scale system with 72 GPUs in one NVLink domain (GB200/GB300) |
| **NVLink / NVSwitch** (A) | GPU-to-GPU interconnect / the switch chip that connects all GPUs |
| **NVLink-C2C** (A) | Coherent chip-to-chip link between Grace and the GPU (900 GB/s) |
| **OOB** (A/P) | Out-of-band management network |
| **OPR / BOD** (P) | Owner's Project Requirements / Basis of Design (commissioning documents) |
| **OSFP / QSFP** | Pluggable transceiver form factors |
| **Oversubscription** (A) | Downlink:uplink bandwidth ratio. AI compute fabrics are 1:1 |
| **PDU / rPDU / RPP** (P) | Power Distribution Unit / rack PDU / remote power panel |
| **PG25** (P) | 25% propylene glycol coolant mix |
| **PM** (P) | Preventive Maintenance |
| **PPE** (P) | Personal Protective Equipment |
| **PSU / VRM** (P) | Power Supply Unit (AC→DC) / Voltage Regulator Module (→ ~1 V at the chip) |
| **PUE / WUE** (A/P) | Power / Water Usage Effectiveness |
| **Punch list** (P) | List of incomplete or defective items to fix before acceptance |
| **QD** (P) | Quick disconnect (dripless fluid coupling) |
| **Rail-optimised** (A) | Topology where GPU *n* of every node connects to leaf *n* |
| **RAG** (A) | Retrieval-Augmented Generation |
| **RAPIDS** (A) | GPU data science libraries (cuDF, cuML) |
| **RDHx** (P) | Rear-door heat exchanger |
| **RDMA** (A) | Remote Direct Memory Access |
| **RoCE** (A) | RDMA over Converged Ethernet (v2 runs over UDP/IP) |
| **Run:ai / KAI** (A) | NVIDIA Kubernetes GPU orchestration / its open-source scheduler |
| **SEL** (A) | BMC System Event Log |
| **SHARP** (A) | In-network reduction on InfiniBand / NVLink switches |
| **SM** (A) | Streaming Multiprocessor: GPU compute block |
| **SOP** (P) | Standard Operating Procedure |
| **SPOF** (P) | Single point of failure |
| **Spectrum-X** (A) | NVIDIA AI Ethernet platform (Spectrum switches + SuperNICs) |
| **STS** (P) | Static Transfer Switch |
| **SU** (A) | Scalable Unit (SuperPOD building block: 32 DGX nodes, or 8 NVL72 racks) |
| **SuperNIC** (A) | NIC optimised for east-west GPU traffic (BlueField-3 SuperNIC, ConnectX-8) |
| **SuperPOD / BasePOD** (A) | NVIDIA turnkey cluster / smaller reference architecture |
| **Tensor Core** (A) | GPU unit for matrix multiply-accumulate |
| **TensorRT / TensorRT-LLM** (A) | NVIDIA inference optimiser / LLM runtime |
| **TF32** (A) | TensorFloat-32: Ampere+ format for FP32 matmuls |
| **Time-slicing** (A) | Sharing a GPU by taking turns (no memory isolation) |
| **Transformer Engine** (A) | Hopper+ hardware and software for automatic FP8/FP4 mixed precision |
| **Triton (Dynamo-Triton)** (A) | NVIDIA Inference Server |
| **UPS** (P) | Uninterruptible Power Supply |
| **vGPU** (A) | NVIDIA virtual GPU software (GPU sharing across VMs) |
| **VESDA** (P) | Very Early Smoke Detection Apparatus |
| **VFD** (P) | Variable Frequency Drive (motor speed control) |
| **XID** (A) | NVIDIA driver error code logged in the kernel log (e.g. 79 = GPU fell off the bus) |
