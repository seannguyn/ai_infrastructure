# NCA-AIIO · AI Infrastructure and Operations (Associate)

## Exam facts
| | |
|---|---|
| Code | **NCA-AIIO** |
| Format | 50 multiple-choice questions · **60 minutes** · online, remote-proctored |
| Price | $125 |
| Prerequisite | "A basic understanding of data center infrastructure" |
| Validity | 2 years; recertify by retaking the exam |
| Passing score | Not published. Target **≥ 85%** on practice |
| Audience | IT professionals new to AI infrastructure and operations: pre-sales, DC ops, sysadmins |
| Official course | *AI Infrastructure and Operations Fundamentals* (self-paced, ~7 h) |
| Register | Certiverse: https://www.certiverse.com/#/checkout/nvidia/store-exam/NCA-AIIO |

## Blueprint → notes map

Approximate question counts assume 50 questions.

### Domain 1 · Essential AI Knowledge: **38% (~19 Qs)**
| # | Objective (official wording) | Note | Lab |
|---|---|---|---|
| 1.1 | Describe the NVIDIA software stack used in an AI environment | [04 Stack, solutions & lifecycle](01-essential-ai-knowledge/04-nvidia-stack-solutions-lifecycle.md) | 🧪 [02](../labs/lab-02-software-stack-containers.md) |
| 1.2 | Compare and contrast training and inference architecture requirements and considerations | [03 Training vs inference](01-essential-ai-knowledge/03-training-vs-inference.md) | 🧪 [03](../labs/lab-03-training-vs-inference.md) |
| 1.3 | Differentiate the concepts of AI, machine learning, and deep learning | [01 AI/ML/DL, adoption, use cases](01-essential-ai-knowledge/01-ai-ml-dl-adoption-use-cases.md) | — |
| 1.4 | Explain the factors contributing to recent rapid improvements and adoption of AI | [01](01-essential-ai-knowledge/01-ai-ml-dl-adoption-use-cases.md) | — |
| 1.5 | Explain the key AI use cases and industries | [01](01-essential-ai-knowledge/01-ai-ml-dl-adoption-use-cases.md) | — |
| 1.6 | Explain the purpose and use case of various NVIDIA solutions | [04](01-essential-ai-knowledge/04-nvidia-stack-solutions-lifecycle.md) | — |
| 1.7 | Describe the software components related to the life cycle of AI development and deployment | [04](01-essential-ai-knowledge/04-nvidia-stack-solutions-lifecycle.md) | 🧪 [03](../labs/lab-03-training-vs-inference.md) |
| 1.8 | Compare and contrast GPU and CPU architectures | [02 GPU vs CPU](01-essential-ai-knowledge/02-gpu-vs-cpu.md) | 🧪 [01](../labs/lab-01-gpu-first-contact.md) |

### Domain 2 · AI Infrastructure: **40% (~20 Qs)**
| # | Objective | Note | Lab |
|---|---|---|---|
| 2.1 | Identify hardware requirements for specific AI training task use cases | [01 Hardware & scaling](02-ai-infrastructure/01-hardware-requirements-and-scaling.md) | 🧪 [01](../labs/lab-01-gpu-first-contact.md) |
| 2.2 | Scale a GPU infrastructure for different use cases | [01](02-ai-infrastructure/01-hardware-requirements-and-scaling.md) | 🧪 [07](../labs/lab-07-multi-gpu-nccl.md) |
| 2.3 | Identify key concepts and high-level specifications related to power and cooling requirements within a data center | [02 Power, cooling & facilities](02-ai-infrastructure/02-power-cooling-facilities.md) | 🧪 [09](../labs/lab-09-power-thermal-telemetry.md) |
| 2.4 | Articulate the key advantages, challenges, and considerations related to on-prem vs cloud infrastructures | [03 On-prem vs cloud](02-ai-infrastructure/03-on-prem-vs-cloud.md) | — |
| 2.5 | Identify key components and considerations of a cluster of an accelerated infrastructure | [01](02-ai-infrastructure/01-hardware-requirements-and-scaling.md) | — |
| 2.6 | Identify facility requirements | [02](02-ai-infrastructure/02-power-cooling-facilities.md) | — |
| 2.7 | Determine networking requirements for AI workloads | [04 Networking](02-ai-infrastructure/04-networking-for-ai-workloads.md) | 🧪 [07](../labs/lab-07-multi-gpu-nccl.md) |
| 2.8 | Identify and describe data center networking protocols and key concepts | [04](02-ai-infrastructure/04-networking-for-ai-workloads.md) | — |
| 2.9 | Identify high-speed data center network options and their use cases | [04](02-ai-infrastructure/04-networking-for-ai-workloads.md) | — |
| 2.10 | Explain the purpose and benefits of a DPU in a data center | [05 DPU](02-ai-infrastructure/05-dpu.md) | — |

### Domain 3 · AI Operations: **22% (~11 Qs)**
| # | Objective | Note | Lab |
|---|---|---|---|
| 3.1 | Describe AI data center management and monitoring essentials | [01 Management & monitoring](03-ai-operations/01-management-and-monitoring.md) | 🧪 [04](../labs/lab-04-gpu-monitoring-dcgm.md) |
| 3.2 | Describe AI cluster orchestration and job scheduling essentials | [02 Orchestration & scheduling](03-ai-operations/02-orchestration-and-scheduling.md) | 🧪 [05](../labs/lab-05-kubernetes-gpu-operator.md), [06](../labs/lab-06-slurm-scheduling.md) |
| 3.3 | Articulate the key measures and criteria related to monitoring GPUs | [03 GPU monitoring](03-ai-operations/03-gpu-monitoring.md) | 🧪 [04](../labs/lab-04-gpu-monitoring-dcgm.md) |
| 3.4 | Identify the key considerations for virtualizing accelerated infrastructure | [04 Virtualization](03-ai-operations/04-virtualization.md) | 🧪 [08](../labs/lab-08-mig-and-virtualization.md), [05](../labs/lab-05-kubernetes-gpu-operator.md) |

## Official course units → notes
| Course unit | Covered in |
|---|---|
| U1 AI Transformation Across Industries · U2 Intro to AI | D1-01, [F01](../00-fundamentals/01-ai-ml-dl-foundations.md) |
| U4 Accelerating AI With GPUs | D1-02, [F02](../00-fundamentals/02-compute-architecture-cpu-gpu.md) |
| U5 AI Software Ecosystem | D1-04, [F04](../00-fundamentals/04-nvidia-software-stack.md) |
| U7 Compute Platforms for AI (7.1 DC platform, 7.4 DPUs) | D2-01, D2-05, [F03](../00-fundamentals/03-nvidia-hardware-platforms.md) |
| U8 Networking for AI | D2-04, [F05](../00-fundamentals/05-networking-for-ai.md) |
| U10/U11 Energy-Efficient Computing | D2-02, [F07](../00-fundamentals/07-electrical-power-fundamentals.md), [F08](../00-fundamentals/08-cooling-thermal-fundamentals.md) |
| U12.4 AI in the Cloud Considerations | D2-03 |
| U13 AI DC Management and Monitoring | D3-01, D3-03, [F11](../00-fundamentals/11-operations-and-monitoring.md) |
| U14 Orchestration, MLOps, Job Scheduling | D3-02, D1-04, [F10](../00-fundamentals/10-linux-containers-orchestration.md) |

## Readiness checklist
Tick an item only when you can explain it **without notes**.

**Domain 1**
- [ ] Explain AI ⊃ ML ⊃ DL ⊃ GenAI with an example of each
- [ ] Name the four drivers of AI adoption, plus milestones (AlexNet 2012, Transformer 2017, ChatGPT 2022)
- [ ] Match 8+ industries to use cases and NVIDIA platforms (Clara, Riva, Merlin, Metropolis, Isaac, Omniverse, Morpheus, DRIVE)
- [ ] Draw the NVIDIA stack: driver → CUDA → CUDA-X → frameworks → TensorRT/Triton/Dynamo → NIM/NeMo → AI Enterprise
- [ ] Explain the difference between TensorRT, Triton, Dynamo and NIM
- [ ] Compare training and inference across 6+ dimensions
- [ ] Explain prefill vs decode, TTFT and throughput
- [ ] Compare CPU and GPU: cores, SIMT, Tensor Cores, HBM, latency vs throughput

**Domain 2**
- [ ] Size GPU memory for a model (bytes per parameter) and pick a GPU class for a use case
- [ ] Explain scale-up vs scale-out and the parallelism types
- [ ] Name cluster components (compute, head, login, storage, 4 networks, management software)
- [ ] Give rack power numbers (legacy 5–15 kW, DGX H100 ~10.2 kW per node, NVL72 ~120–132 kW) and explain why liquid cooling is needed
- [ ] Define PUE and calculate it
- [ ] List facility requirements (power, cooling, floor loading, space, connectivity, delivery path)
- [ ] Argue on-prem vs cloud vs hybrid: CapEx/OpEx, utilisation, data gravity, sovereignty, lead times
- [ ] Explain InfiniBand vs RoCE vs Spectrum-X, RDMA, GPUDirect, NVLink/NVSwitch
- [ ] Explain leaf-spine, rail-optimised, non-blocking
- [ ] Explain what a DPU offloads and why it improves security

**Domain 3**
- [ ] Explain BMC, IPMI, Redfish and the OOB network
- [ ] Name the monitoring tools: nvidia-smi, DCGM, dcgm-exporter + Prometheus + Grafana, BCM, Mission Control
- [ ] List 8+ GPU metrics (utilisation, SM active, memory, temperature, power, clocks/throttle reasons, ECC, XID, NVLink/PCIe)
- [ ] Explain why "GPU util 100%" can still mean poor efficiency
- [ ] Compare Kubernetes and Slurm, and explain the GPU Operator and Run:ai
- [ ] Compare passthrough, vGPU, MIG, time-slicing and MPS: isolation, use case, licensing

## Files in this folder
- [cheatsheet.md](cheatsheet.md): the one-page review for the night before
- [practice-questions.md](practice-questions.md): 60 original questions with explanations
