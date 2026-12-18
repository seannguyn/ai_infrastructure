# 04 · The NVIDIA Software Stack

> **Used by:** NCA-AIIO 1.1, 1.6, 1.7, 3.1, 3.2 · NCP-AII / NCP-AIO (heavily)
> **Labs:** 🧪 [Lab 02 – Software stack & containers](../labs/lab-02-software-stack-containers.md) · 🧪 [Lab 03 – Training vs inference](../labs/lab-03-training-vs-inference.md)

## Learning objectives
- Draw the stack from silicon to application, and put each NVIDIA product on the right layer.
- Explain how the driver relates to the CUDA toolkit, and what "CUDA Version" in `nvidia-smi` really means.
- Explain what NGC, NVIDIA AI Enterprise, NIM, NeMo, TensorRT, Triton/Dynamo and RAPIDS are for.
- Know the infrastructure software: GPU Operator, Network Operator, DCGM, Base Command Manager, Mission Control, Run:ai.

---

## 1. The stack in one picture

```mermaid
flowchart TB
  APP["Applications & AI agents<br/>chatbots · copilots · vision · recommenders"]
  ENT["NVIDIA AI Enterprise (licensed, supported software suite)<br/>NIM · NeMo · Blueprints · Riva · Morpheus · Clara · Metropolis …"]
  FW["Frameworks<br/>PyTorch · JAX · TensorFlow · RAPIDS · NeMo · Megatron"]
  INF["Inference optimisation & serving<br/>TensorRT · TensorRT-LLM · Triton (Dynamo-Triton) · Dynamo"]
  LIB["CUDA-X libraries<br/>cuBLAS · cuDNN · NCCL · cuFFT · CUTLASS · cuSPARSE · DALI · Magnum IO"]
  CUDA["CUDA toolkit & runtime (nvcc, libcudart)"]
  DRV["NVIDIA driver (kernel module + libcuda) · firmware"]
  OS["OS: Ubuntu / RHEL / DGX OS · container runtime + NVIDIA Container Toolkit"]
  ORCH["Infra & orchestration (side layer)<br/>Kubernetes + GPU Operator / Network Operator · Slurm · Run:ai<br/>Base Command Manager · Mission Control · DCGM"]
  HW["Hardware: GPU · DPU · NIC · NVLink · Grace CPU"]
  APP --> ENT --> FW --> INF --> LIB --> CUDA --> DRV --> OS --> HW
  ORCH -.manages.-> OS
```

Read it bottom-up: **hardware → driver → CUDA → libraries → frameworks → serving → enterprise suite → apps**, with orchestration and management running alongside.

---

## 2. The foundation: driver, CUDA, container toolkit

| Component | What it is | Key facts |
|---|---|---|
| **NVIDIA driver** | Kernel module (`nvidia.ko`) + user-space library (`libcuda.so`) + `nvidia-smi` | It must exist on the **host**. Data center branches include **Production Branch (PB)** and **Long-Term Support Branch (LTSB)** |
| **CUDA toolkit** | Compiler (`nvcc`), runtime (`libcudart`), headers, tools | Can live **inside the container**, so different containers can use different CUDA versions on one host |
| **CUDA compatibility** | Rules for mixing driver and toolkit versions | A **newer driver runs apps built with older CUDA** (backward compatible). Minor-version compatibility lets 12.x apps run on any 12.x-era driver. The **forward-compatibility package** lets data center GPUs run newer CUDA on an older driver |
| **NVIDIA Container Toolkit** | Hooks into Docker, containerd or CRI-O to expose GPUs and inject the host driver libraries into containers | `nvidia-ctk runtime configure --runtime=docker`, then `docker run --gpus all` |
| **Fabric Manager** | Service that configures **NVSwitch** on HGX/DGX systems | Without it, multi-GPU NVSwitch systems won't initialise CUDA |
| **DOCA / DOCA-OFED** | Drivers and SDK for ConnectX NICs and BlueField DPUs (it replaces MLNX_OFED) | Needed for RDMA (InfiniBand/RoCE) |

🎯 **"CUDA Version: 13.0" in `nvidia-smi` is the highest CUDA version the installed *driver* supports.** It is **not** the installed toolkit. `nvcc --version` shows the toolkit. You'll see this yourself in Lab 02.

```mermaid
flowchart LR
  subgraph Host
    D[NVIDIA driver<br/>kernel module + libcuda]
    CT[NVIDIA Container Toolkit]
  end
  subgraph C1[Container A]
    A1[PyTorch + CUDA 12.8 runtime]
  end
  subgraph C2[Container B]
    A2[TensorRT-LLM + CUDA 13.0 runtime]
  end
  CT -->|mounts libcuda + /dev/nvidia*| C1
  CT -->|mounts libcuda + /dev/nvidia*| C2
  C1 --> D
  C2 --> D
```

---

## 3. CUDA-X libraries (the moat)

| Library | Purpose |
|---|---|
| **cuBLAS** | Dense linear algebra (GEMM), the core of DL |
| **cuDNN** | Deep neural network primitives: convolutions, attention, normalisation |
| **NCCL** ("nickel") | **Collective communication**: all-reduce, all-gather and others across GPUs and nodes over NVLink, PCIe, InfiniBand or RoCE |
| **CUTLASS** | Templates for writing custom high-performance GEMM kernels |
| **cuFFT / cuSPARSE / cuSOLVER / cuRAND** | FFTs, sparse math, solvers, random numbers |
| **DALI** | GPU-accelerated data loading and augmentation, which removes CPU bottlenecks |
| **RAPIDS** (cuDF, cuML, cuGraph) | GPU data science: pandas-, scikit-learn- and NetworkX-like APIs. Works with XGBoost and Spark |
| **Magnum IO** | Umbrella for I/O: **GPUDirect RDMA, GPUDirect Storage**, NCCL, NVSHMEM, UCX, SHARP |
| **cuOpt** | Route and logistics optimisation |
| **Triton language / CUDA Python** | Easier GPU programming from Python. (OpenAI's Triton *language* is unrelated to the Triton *Inference Server*.) |

---

## 4. Frameworks and development tools

| Tool | What it does |
|---|---|
| **PyTorch / JAX / TensorFlow** | DL frameworks that call cuDNN, cuBLAS and NCCL underneath |
| **NeMo framework** | NVIDIA's end-to-end framework to **build, customise and deploy generative AI** (LLM, speech, multimodal). It is built on Megatron-Core for large-scale parallelism |
| **NeMo microservices** | **Curator** (data curation), **Customizer** (fine-tuning), **Evaluator**, **Guardrails** (safety and topical rails), **Retriever** (RAG embedding and reranking) |
| **Megatron-LM / Megatron-Core** | Library for training huge transformers with tensor, pipeline and sequence parallelism |
| **AI Workbench** | Desktop tool for creating reproducible GPU dev environments that move between a laptop, the data center and the cloud |
| **Nsight Systems / Nsight Compute** | Profilers for a whole application timeline, and per kernel |
| **Model Optimizer** | Quantization (FP8/INT4/FP4), pruning, distillation before deployment |

---

## 5. Inference: TensorRT → Triton → Dynamo → NIM

| Product | Layer | One-liner |
|---|---|---|
| **TensorRT** | Optimiser/compiler | Takes a trained model and produces an optimised **engine**: layer fusion, precision calibration (FP16/INT8/FP8), kernel auto-tuning |
| **TensorRT-LLM** | LLM-specific optimiser and runtime | In-flight batching, paged KV cache, FP8/FP4, speculative decoding, multi-GPU |
| **Triton Inference Server** (now **Dynamo-Triton**) | Model server | Serves many models and frameworks (TensorRT, PyTorch, ONNX, Python, vLLM) over HTTP/gRPC with **dynamic batching**, model ensembles and metrics |
| **NVIDIA Dynamo** | Distributed inference framework (2025) | Data center-scale LLM serving: **disaggregated prefill/decode**, KV-cache-aware routing, KV offload. Open source |
| **NIM** (NVIDIA Inference Microservices) | Packaged deployable | A **prebuilt container** holding a model + optimised engine + server with an **industry-standard (OpenAI-compatible) API**. "Deploy in 5 minutes." Part of NVIDIA AI Enterprise |
| **AI Blueprints** | Reference apps | Sample workflows (RAG, video search, digital human) built from NIM microservices |

🎯 **How to tell them apart:** TensorRT *optimises* a model. Triton *serves* models. Dynamo *distributes* LLM serving across many GPUs and nodes. NIM *packages* a model, an engine and a server into one container with a standard API.

---

## 6. Distribution and licensing

| Item | What it is |
|---|---|
| **NGC catalog** (`catalog.ngc.nvidia.com`, `nvcr.io`) | NVIDIA's hub of **GPU-optimised containers** (PyTorch, TensorFlow, Triton …, released monthly as `YY.MM`), **pretrained models**, **Helm charts** and resources. Many items are free; some need an NGC API key |
| **NVIDIA AI Enterprise (NVAIE)** | A **licensed, supported, security-patched** suite of the software above (NIM, NeMo, Triton, TensorRT, RAPIDS, GPU and Network Operators, **vGPU for compute** …). Licensed per GPU. It runs on certified systems, on DGX, and in the cloud. It offers **production branches** and long-term support |
| **DGX OS** | Ubuntu-based OS for DGX systems, preconfigured with drivers, DOCA and tools |
| **Omniverse** | Platform for 3D simulation and **digital twins** (OpenUSD) |
| **Fleet Command** | Cloud service to deploy and manage AI at the **edge** |

---

## 7. Infrastructure and operations software (AIIO Domain 3)

| Tool | Scope | What it does |
|---|---|---|
| **nvidia-smi** | One node | CLI to query and manage GPUs: utilisation, memory, power, clocks, MIG, ECC, topology |
| **DCGM** (Data Center GPU Manager) | Node to cluster | **Health checks, diagnostics** (`dcgmi diag`), **telemetry**, policies and job stats. **dcgm-exporter** feeds Prometheus |
| **NVSM** | DGX node | NVIDIA System Management: DGX health and support bundles |
| **GPU Operator** | Kubernetes | Automates the **driver, container toolkit, device plugin, GPU Feature Discovery, DCGM exporter, MIG Manager** and more on every GPU node |
| **Network Operator** | Kubernetes | Automates **DOCA-OFED drivers, RDMA, SR-IOV** and secondary networks for high-speed NICs |
| **Base Command Manager (BCM)** | Cluster | **Cluster provisioning and management**: bare-metal provisioning (PXE/images), monitoring, Slurm/Kubernetes setup, user management. Formerly *Bright Cluster Manager* |
| **NVIDIA Mission Control** | AI factory | Full-stack operations software for SuperPOD/NVL72: BCM + Run:ai + telemetry, **autonomous job recovery**, BMS/facility integration (power and leak detection) |
| **Run:ai** | Kubernetes GPU orchestration | GPU pooling, **fractional GPUs**, quotas and fair-share, scheduling for AI teams. Its scheduler is open source as **KAI Scheduler** |
| **Base Command Platform** | SaaS | Job and workflow management for DGX Cloud |
| **DOCA** | BlueField/ConnectX | SDK and services for DPU-accelerated networking, storage and security |

---

## 8. NVIDIA "solutions" you may be asked about (AIIO 1.6)

| Domain | Product | Purpose |
|---|---|---|
| Healthcare | **Clara**, BioNeMo, Parabricks | Medical imaging, drug discovery, genomics |
| Speech AI | **Riva** | Speech recognition (ASR), text-to-speech, translation |
| Cybersecurity | **Morpheus** | AI pipelines for threat and anomaly detection |
| Vision / smart spaces | **Metropolis**, DeepStream, TAO | Video analytics |
| Recommenders | **Merlin** | Large-scale recommender training and inference |
| Robotics | **Isaac** (Sim, Lab, ROS), **GR00T**, Jetson | Robot simulation, training and deployment |
| World models | **Cosmos** | Generative world foundation models for physical AI |
| Autonomous vehicles | **DRIVE** | AV compute and software |
| Digital twins | **Omniverse** | 3D simulation and collaboration |
| Telecom | **Aerial** | GPU-accelerated 5G/6G RAN |
| Climate | **Earth-2** | Weather and climate digital twin |
| Edge management | **Fleet Command** | Remote deployment at the edge |
| Data science | **RAPIDS** | GPU pandas, scikit-learn, Spark |

---

## Check yourself
1. `nvidia-smi` shows "CUDA Version: 12.8" but `nvcc --version` shows 12.4. Is something broken?
2. Which component lets a container see the GPU, and does the container need its own driver?
3. You need to serve an LLM to developers with an OpenAI-compatible API as fast as possible. Which NVIDIA product fits?
4. What does NCCL do, and which networks can it use?
5. What is the difference between Base Command Manager and the GPU Operator?

<details><summary>Answers</summary>

1. No. 12.8 is the highest CUDA version the driver supports, and 12.4 is the installed toolkit. A newer driver runs older CUDA.
2. The **NVIDIA Container Toolkit**. No: it mounts the host's driver libraries and device files into the container. The container brings its own CUDA *runtime*.
3. **NIM**: a prebuilt container with an optimised engine and a standard API.
4. Collective communication (all-reduce, all-gather and others) between GPUs over **NVLink/NVSwitch, PCIe, shared memory, InfiniBand and RoCE/Ethernet**.
5. **BCM** manages a whole cluster: bare-metal provisioning, monitoring and setting up the scheduler. The **GPU Operator** runs *inside Kubernetes* and automates the GPU software stack on each node.
</details>

## References
- NVIDIA AI Enterprise: https://www.nvidia.com/en-us/data-center/products/ai-enterprise/
- NGC catalog: https://catalog.ngc.nvidia.com/
- CUDA compatibility: https://docs.nvidia.com/deploy/cuda-compatibility/
- GPU Operator: https://docs.nvidia.com/datacenter/cloud-native/gpu-operator/latest/
- NVIDIA blog, *GPU Operator: Simplifying GPU management in Kubernetes*: https://developer.nvidia.com/blog/nvidia-gpu-operator-simplifying-gpu-management-in-kubernetes/
- TensorRT: https://developer.nvidia.com/tensorrt
- NIM: https://developer.nvidia.com/nim
- Dynamo: https://developer.nvidia.com/dynamo
- Base Command Manager: https://docs.nvidia.com/base-command-manager/
- Mission Control: https://docs.nvidia.com/mission-control/
