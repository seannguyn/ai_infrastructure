# D1-04 · NVIDIA Software Stack, Solutions & AI Lifecycle

> **Exam:** NCA-AIIO · Domain 1 · Objectives **1.1, 1.6, 1.7**
> **Deep dive first:** [F04 NVIDIA software stack](../../00-fundamentals/04-nvidia-software-stack.md) · [F01 §8 lifecycle](../../00-fundamentals/01-ai-ml-dl-foundations.md#8-the-ai-lifecycle-aiio-17)
> **Labs:** 🧪 [Lab 02](../../labs/lab-02-software-stack-containers.md) (driver/CUDA/containers/NGC) · 🧪 [Lab 03](../../labs/lab-03-training-vs-inference.md) (train → serve)

## What the exam wants
- **1.1** Describe the layers of the NVIDIA stack used in an AI environment.
- **1.6** Give the purpose and use case of NVIDIA solutions (hardware, software and platforms).
- **1.7** Map software components to the lifecycle: data prep → train → optimise → deploy → monitor.

---

## 1.1 · The stack: draw it from memory

```mermaid
flowchart TB
  A["7 · Applications / AI agents"]
  B["6 · NVIDIA AI Enterprise: NIM, NeMo, Blueprints, Riva, Morpheus, Clara, Metropolis…"]
  C["5 · Serving & optimisation: TensorRT, TensorRT-LLM, Triton (Dynamo-Triton), Dynamo"]
  D["4 · Frameworks: PyTorch, JAX, TensorFlow, RAPIDS, NeMo/Megatron"]
  E["3 · CUDA-X libraries: cuDNN, cuBLAS, NCCL, DALI, CUTLASS, Magnum IO"]
  F["2 · CUDA toolkit/runtime + NVIDIA driver + Container Toolkit"]
  G["1 · Hardware: GPU, DPU, NIC, NVLink, Grace"]
  A --> B --> C --> D --> E --> F --> G
  H["Side layer: orchestration & management<br/>K8s + GPU/Network Operator · Slurm · Run:ai · BCM · Mission Control · DCGM"] -.-> F
  I["Distribution: NGC catalog (containers, models, Helm charts)"] -.-> D
```

**What an exam answer should say:** "The NVIDIA AI stack runs from GPU hardware through the driver and CUDA, then the CUDA-X libraries (cuDNN, NCCL), the frameworks, and inference optimisation and serving (TensorRT, Triton, Dynamo). It is packaged as NGC containers and licensed and supported as NVIDIA AI Enterprise, which includes NIM and NeMo. Kubernetes and the GPU Operator, Slurm, Base Command Manager and DCGM manage it."

## 1.6 · NVIDIA solutions: purpose → product

### Infrastructure
| Need | Product |
|---|---|
| Turnkey AI system | **DGX** (B200/B300/GB200/GB300), **DGX SuperPOD** / BasePOD |
| GPU baseboard for OEM servers | **HGX** |
| Modular server reference architecture | **MGX** |
| Desktop AI supercomputer | **DGX Spark**, **DGX Station** |
| AI infrastructure as a service | **DGX Cloud** |
| GPU-to-GPU fabric | **NVLink / NVSwitch** |
| InfiniBand | **Quantum** switches + **ConnectX** |
| AI Ethernet | **Spectrum-X** (Spectrum switches + SuperNICs) |
| Infrastructure offload and security | **BlueField DPU** + DOCA |
| Edge AI | **Jetson**, **IGX**, Fleet Command |

### Software and platforms
| Need | Product |
|---|---|
| Deploy optimised models quickly with standard APIs | **NIM** |
| Build or customise generative AI (curate, fine-tune, evaluate, guardrail, retrieve) | **NeMo** framework + NeMo microservices |
| Optimise a trained model for inference | **TensorRT** / **TensorRT-LLM** / Model Optimizer |
| Serve many models with dynamic batching | **Triton Inference Server** (Dynamo-Triton) |
| Data center-scale LLM serving (disaggregated) | **Dynamo** |
| Supported enterprise software suite | **NVIDIA AI Enterprise** |
| GPU-optimised containers and models | **NGC** |
| GPU data science (pandas, scikit-learn, Spark) | **RAPIDS** |
| Kubernetes GPU stack automation | **GPU Operator** (+ **Network Operator**) |
| GPU health and telemetry | **DCGM** |
| Cluster provisioning and management | **Base Command Manager** |
| AI factory operations | **Mission Control** |
| AI workload scheduling on K8s (quotas, fractional GPUs) | **Run:ai** / KAI Scheduler |
| Reproducible dev environments | **AI Workbench** |
| Digital twins and 3D simulation | **Omniverse** |
| Industry stacks | Clara (health), Riva (speech), Merlin (recsys), Metropolis (vision), Isaac (robotics), DRIVE (AV), Morpheus (security), Aerial (telecom), Earth-2 (climate), Cosmos (world models) |

## 1.7 · Lifecycle mapping

| Lifecycle stage | Activities | NVIDIA / ecosystem components |
|---|---|---|
| Data ingestion and prep | ETL, cleaning, labelling, curation, synthetic data | **RAPIDS**, **NeMo Curator**, DALI, Omniverse/Cosmos (synthetic data) |
| Development and training | Experiment, train, fine-tune | **NGC** containers (PyTorch), **NeMo**, Megatron, **NCCL**, AI Workbench, Slurm/Run:ai |
| Evaluation and safety | Accuracy, bias, red-teaming, guardrails | NeMo Evaluator, **NeMo Guardrails** |
| Optimisation | Quantize, prune, compile | **TensorRT**, **TensorRT-LLM**, Model Optimizer |
| Deployment and serving | Expose as an API, scale | **NIM**, **Triton**, **Dynamo**, Kubernetes + GPU Operator |
| Operations and monitoring | Telemetry, drift, capacity | **DCGM** + Prometheus/Grafana, Mission Control, BCM |
| Governance and support | Versioning, security patches, support SLAs | **NVIDIA AI Enterprise**, NGC (signed, scanned containers), MLflow |

**MLOps** applies CI/CD + monitoring to models, versioning data, code and models together. Its tools include Kubeflow, MLflow and Run:ai.

---

## 🎯 Traps
- **NGC vs NVIDIA AI Enterprise:** NGC is the *catalog and registry*. NVAIE is the *licensed, supported software suite*. Some NGC content is part of NVAIE.
- **TensorRT vs Triton:** TensorRT optimises a model into an engine. Triton serves models, including TensorRT engines.
- **NIM vs NeMo:** NIM *deploys* (inference microservices). NeMo *builds and customises* (training, fine-tuning, guardrails), though NeMo Retriever microservices are also offered as NIMs.
- **BCM vs Base Command Platform:** BCM manages on-prem clusters. Base Command Platform is SaaS for DGX Cloud.
- **DCGM vs nvidia-smi:** nvidia-smi is a per-node CLI. DCGM is a fleet-scale health, diagnostics and telemetry framework with an exporter.
- **Driver vs toolkit:** the driver must be on the host. The CUDA toolkit or runtime can live in the container.

## Check yourself
1. Which component optimises a trained neural network for low-latency inference by fusing layers and calibrating to lower precision?
   A) NCCL  B) TensorRT  C) DCGM  D) RAPIDS
2. A team wants to deploy a Llama model with an OpenAI-compatible API in minutes, with enterprise support. What should they use?
   A) cuDNN  B) NIM (via NVIDIA AI Enterprise)  C) Base Command Manager  D) DALI
3. Which library handles multi-GPU and multi-node collective communication?
   A) cuBLAS  B) NCCL  C) TensorRT  D) cuDF
4. Which software automates driver, toolkit and device-plugin deployment on Kubernetes GPU nodes?
5. Which NVIDIA product is used for 3D digital twins of factories?
6. Place in lifecycle order: TensorRT, NeMo Curator, NIM, DCGM, NeMo fine-tuning.

<details><summary>Answers</summary>

1. **B**.
2. **B**.
3. **B**.
4. The **GPU Operator**.
5. **Omniverse**.
6. NeMo Curator (data) → NeMo fine-tuning (train) → TensorRT (optimise) → NIM (deploy) → DCGM (monitor).
</details>
