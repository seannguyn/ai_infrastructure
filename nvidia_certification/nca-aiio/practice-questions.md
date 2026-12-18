# NCA-AIIO Practice Questions (60)

> **Original questions** written from the official exam blueprint to test understanding. They are **not** real exam items.
> Weighting follows the blueprint: D1 = 23 questions (38%), D2 = 24 (40%), D3 = 13 (22%).
> **How to use:** answer all 60 in one sitting (~70 min), *then* open the answers. Target **≥ 85% twice** before booking. For every miss, re-read the linked note. Don't just memorise the letter.

**Score tracker:** Attempt 1: ___ /60 · Attempt 2: ___ /60 · Weakest domain: ______

---

## Domain 1: Essential AI Knowledge (Q1–Q23)

**Q1 (1.3).** Which statement best describes the relationship between AI, machine learning and deep learning?
- A) AI contains machine learning, which contains deep learning
- B) Deep learning contains machine learning, which contains AI
- C) Machine learning and deep learning are unrelated to AI
- D) AI is a subset of deep learning

<details><summary>Answer</summary>

**A.** AI is the broad field. ML is the approach of learning from data. DL is ML with deep (multi-layer) neural networks. → [F01](../00-fundamentals/01-ai-ml-dl-foundations.md)
</details>

**Q2 (1.3).** A model that produces new images or text from a prompt is an example of:
- A) A discriminative classifier
- B) Generative AI
- C) A rule-based expert system
- D) Unsupervised clustering

<details><summary>Answer</summary>

**B.** Generative AI creates new content. Discriminative models classify or predict labels for existing inputs.
</details>

**Q3 (1.8).** What is the main architectural reason GPUs outperform CPUs on deep learning training?
- A) GPUs have better branch prediction
- B) GPUs have larger per-core L1 caches
- C) GPUs have thousands of simpler cores built for massively parallel throughput
- D) GPUs run at much higher clock speeds

<details><summary>Answer</summary>

**C.** DL is dominated by parallel matrix operations. GPUs trade per-thread latency for massive parallel throughput, and CPUs are optimised the other way. GPU clocks are usually *lower* than CPU clocks. → [AIIO 1.8](01-essential-ai-knowledge/02-gpu-vs-cpu.md)
</details>

**Q4 (1.8).** Which task is better suited to the CPU in an AI server?
- A) Running the OS, orchestrating the job and branch-heavy serial logic
- B) Batched convolution
- C) Large dense matrix multiplication
- D) Attention computation in a transformer

<details><summary>Answer</summary>

**A.** CPUs excel at serial, branchy control work: OS, scheduling, I/O orchestration and some data preprocessing. The others are parallel maths that belongs on GPUs.
</details>

**Q5 (1.8).** Tensor Cores primarily accelerate:
- A) Video decoding
- B) PCIe data transfers
- C) Matrix multiply-accumulate operations in reduced and mixed precision
- D) Integer branch logic

<details><summary>Answer</summary>

**C.** Tensor Cores are specialised units for matrix multiply-accumulate in FP16/BF16/TF32/FP8/FP4 (and INT8), which is the core of DL maths.
</details>

**Q6 (1.8).** Why does mixed-precision training (e.g. BF16 with FP32 master weights) usually speed up training?
- A) It doubles GPU memory capacity in hardware
- B) It uses Tensor Cores at higher throughput and moves fewer bytes, while FP32 master weights keep accuracy
- C) It disables the backward pass
- D) It runs the model on the CPU and GPU at the same time

<details><summary>Answer</summary>

**B.** Lower-precision maths runs much faster on Tensor Cores and halves memory traffic. Keeping a master copy in FP32 (plus loss scaling for FP16) preserves accuracy. → 🧪 [Lab 03](../labs/lab-03-training-vs-inference.md)
</details>

**Q7 (1.2).** Which statement about training vs inference is correct?
- A) Inference needs a backward pass to compute gradients
- B) Training is measured mainly by per-request latency
- C) Training needs gradients, optimizer state and stored activations, so it usually needs far more memory and compute
- D) Inference always runs in FP64 for accuracy

<details><summary>Answer</summary>

**C.** Training does forward + backward + optimizer updates and keeps extra state. Inference is forward-only and is judged on latency and throughput. → [AIIO 1.2](01-essential-ai-knowledge/03-training-vs-inference.md)
</details>

**Q8 (1.2).** For an interactive LLM chatbot, which metrics matter most to the user's experience?
- A) Time to first token (TTFT) and time per output token
- B) Checkpoint write speed
- C) Images per second
- D) FP64 TFLOPS

<details><summary>Answer</summary>

**A.** Users feel TTFT (how long before text appears) and the token streaming rate. Throughput (tokens/s across all users) matters to the operator's cost.
</details>

**Q9 (1.2).** An inference server raises its batch size (or concurrency). What usually happens?
- A) Total throughput rises, but per-request latency can rise
- B) GPU memory use falls
- C) Nothing changes
- D) Throughput and latency both fall

<details><summary>Answer</summary>

**A.** Batching makes better use of the GPU (more tokens/s overall), but each request waits for and shares the GPU with others. Capacity planning = the highest throughput that still meets the latency SLO.
</details>

**Q10 (1.2).** What is fine-tuning?
- A) Splitting a GPU into MIG instances
- B) Converting a model to FP64
- C) Training a model from random weights on a huge dataset
- D) Adapting a pretrained model with a smaller domain-specific dataset, which needs much less compute than pretraining

<details><summary>Answer</summary>

**D.** Fine-tuning (including parameter-efficient methods like LoRA) adapts an existing foundation model to a task or domain.
</details>

**Q11 (1.4).** A company wants an LLM to answer questions from its internal policy documents, which change weekly, without retraining the model. Which approach fits best?
- A) Retrieval-augmented generation (RAG)
- B) Running the model in FP64
- C) Disabling the KV cache
- D) Pretraining a new model each week

<details><summary>Answer</summary>

**A.** RAG retrieves the relevant documents at query time (via embeddings and a vector database) and adds them to the prompt, so the knowledge stays current without retraining.
</details>

**Q12 (1.5).** Which combination best explains the rapid growth of AI adoption over the last decade?
- A) Tape-based storage
- B) Faster single-core CPUs and smaller datasets
- C) The end of networking
- D) GPU-accelerated computing, large datasets and better algorithms such as transformers

<details><summary>Answer</summary>

**D.** Compute (GPUs), data and algorithms, plus mature software ecosystems, together made modern AI practical.
</details>

**Q13 (1.1).** Which NVIDIA library provides optimised collective communication (all-reduce, all-gather) for multi-GPU and multi-node training?
- A) NCCL
- B) TensorRT
- C) cuDNN
- D) DALI

<details><summary>Answer</summary>

**A.** NCCL (NVIDIA Collective Communications Library). cuDNN = DL primitives, TensorRT = inference optimisation, DALI = data loading. → [F04](../00-fundamentals/04-nvidia-software-stack.md)
</details>

**Q14 (1.1).** On a GPU server that runs containerised AI workloads, which software must be installed on the **host**?
- A) cuDNN
- B) The NVIDIA driver (plus the container toolkit)
- C) PyTorch
- D) The full CUDA toolkit with nvcc

<details><summary>Answer</summary>

**B.** The kernel driver lives on the host. CUDA libraries and frameworks ship inside containers. → 🧪 [Lab 02](../labs/lab-02-software-stack-containers.md)
</details>

**Q15 (1.7).** TensorRT is best described as:
- A) A distributed training framework
- B) A GPU monitoring daemon
- C) A cluster job scheduler
- D) An SDK that optimises trained models for inference (layer fusion, precision calibration, kernel auto-tuning)

<details><summary>Answer</summary>

**D.** TensorRT (and TensorRT-LLM for LLMs) compiles models into optimised inference engines.
</details>

**Q16 (1.7).** What is NVIDIA NIM?
- A) A GPU product line
- B) A network switch operating system
- C) A CUDA compiler
- D) Pre-built, optimised inference microservices for models, exposed through industry-standard APIs

<details><summary>Answer</summary>

**D.** NIM packages a model, an optimised runtime and an API (e.g. OpenAI-compatible) into a container, so deployment takes minutes.
</details>

**Q17 (1.7).** Which is a key capability of Triton Inference Server?
- A) It only serves TensorFlow models
- B) It serves models from several frameworks, with dynamic batching and concurrent model execution
- C) It trains models from scratch
- D) It replaces the GPU driver

<details><summary>Answer</summary>

**B.** Triton supports TensorRT, PyTorch, ONNX, Python backends and more, with dynamic batching and multiple model instances per GPU.
</details>

**Q18 (1.7).** A data team wants to speed up pandas-style dataframe ETL on GPUs with minimal code changes. Which NVIDIA software fits?
- A) Fabric Manager
- B) NCCL
- C) TensorRT
- D) RAPIDS (cuDF)

<details><summary>Answer</summary>

**D.** RAPIDS cuDF provides GPU dataframes with a pandas-like API. cuML covers classical ML.
</details>

**Q19 (1.6).** Which GPU architecture introduced the Transformer Engine with FP8 support for training?
- A) Volta
- B) Turing
- C) Hopper
- D) Ampere

<details><summary>Answer</summary>

**C.** Hopper (H100). Blackwell added a 2nd-generation Transformer Engine with FP4. → [F03](../00-fundamentals/03-nvidia-hardware-platforms.md)
</details>

**Q20 (1.6).** Which feature first appeared with the Ampere A100?
- A) NVLink-C2C
- B) FP4 precision
- C) The first Tensor Cores
- D) Multi-Instance GPU (MIG)

<details><summary>Answer</summary>

**D.** A100 introduced MIG (and TF32). The first Tensor Cores came with Volta. NVLink-C2C came with Grace Hopper. FP4 came with Blackwell.
</details>

**Q21 (1.6).** What does Blackwell's 2nd-generation Transformer Engine add?
- A) Removal of NVLink
- B) Only INT1 support
- C) Support for 4-bit floating point (FP4) to raise inference throughput
- D) FP64 Tensor Core removal

<details><summary>Answer</summary>

**C.** FP4 (with micro-scaling formats) roughly doubles throughput over FP8 for suitable models, especially inference.
</details>

**Q22 (1.1).** What is NGC?
- A) A cooling standard
- B) A network protocol
- C) A DPU model
- D) NVIDIA's catalog of GPU-optimised containers, pretrained models, Helm charts and SDKs

<details><summary>Answer</summary>

**D.** The NGC catalog hosts tested, monthly-updated containers (e.g. `nvcr.io/nvidia/pytorch:YY.MM-py3`) plus models and resources.
</details>

**Q23 (1.1).** What does NVIDIA AI Enterprise mainly provide?
- A) A supported, secured, production-grade AI software suite (frameworks, NIM, tools) with enterprise support and long-term branches
- B) Free consumer graphics drivers
- C) A public cloud region
- D) GPU hardware

<details><summary>Answer</summary>

**A.** It adds enterprise support, security patching, certified systems and production branches on top of NVIDIA's AI software. → [AIIO 1.1/1.6/1.7](01-essential-ai-knowledge/04-nvidia-stack-solutions-lifecycle.md)
</details>

---

## Domain 2: AI Infrastructure (Q24–Q47)

**Q24 (2.1).** Which GPU specification matters most when serving a very large LLM with long context windows?
- A) PCIe generation
- B) Number of display outputs
- C) GPU memory (HBM) capacity and bandwidth
- D) CPU clock speed

<details><summary>Answer</summary>

**C.** The weights plus the KV cache must fit in GPU memory, and decode speed is bound by memory bandwidth. That's why H200/B200-class GPUs with more HBM suit long-context serving.
</details>

**Q25 (2.2).** What is the difference between scale-up and scale-out?
- A) Scale-up only applies to storage
- B) They mean the same thing
- C) Scale-up adds GPUs inside one high-bandwidth domain (NVLink); scale-out connects more nodes over a network fabric
- D) Scale-up adds nodes over Ethernet; scale-out adds memory to a GPU

<details><summary>Answer</summary>

**C.** Scale-up: a bigger NVLink domain (8-GPU HGX → 72-GPU NVL72). Scale-out: more nodes over InfiniBand or Ethernet. → [AIIO 2.1/2.2/2.5](02-ai-infrastructure/01-hardware-requirements-and-scaling.md)
</details>

**Q26 (2.2).** Why is tensor parallelism usually kept inside an NVLink domain?
- A) InfiniBand can't carry tensors
- B) It needs no communication at all
- C) It needs very high-bandwidth, low-latency communication at every layer
- D) NVLink is cheaper than PCIe

<details><summary>Answer</summary>

**C.** TP exchanges activations within every layer, so it needs NVLink bandwidth. Data parallelism (one gradient all-reduce per step) tolerates the slower scale-out network. → [F05 §7](../00-fundamentals/05-networking-for-ai.md#7-parallelism--why-the-network-matters)
</details>

**Q27 (2.5).** How are the 8 GPUs inside a DGX H100 connected to each other?
- A) NVLink through NVSwitch chips, with 900 GB/s per GPU
- B) 10 GbE
- C) PCIe only
- D) InfiniBand cables between GPUs

<details><summary>Answer</summary>

**A.** NVSwitch gives all-to-all NVLink connectivity. `nvidia-smi topo -m` shows `NV18` between every pair. → 🧪 [Lab 07](../labs/lab-07-multi-gpu-nccl.md)
</details>

**Q28 (2.5).** A GB200 NVL72 rack contains:
- A) 72 GPUs connected only by InfiniBand
- B) 72 Blackwell GPUs and 36 Grace CPUs in a single NVLink domain
- C) 36 Blackwell GPUs and 72 Grace CPUs
- D) 8 GPUs connected by PCIe

<details><summary>Answer</summary>

**B.** 18 compute trays (2 GB200 superchips each = 4 GPUs + 2 Grace CPUs) + 9 NVLink switch trays, liquid-cooled, ~120–132 kW per rack.
</details>

**Q29 (2.5).** What is NVIDIA DGX SuperPOD?
- A) A software licence
- B) A reference architecture of DGX systems, networking, storage and software, deployed in scalable units
- C) A cooling product
- D) A single workstation GPU

<details><summary>Answer</summary>

**B.** It's a validated blueprint for building AI clusters (data centres) out of repeatable scalable units (SUs).
</details>

**Q30 (2.5).** What is NVIDIA MGX?
- A) A monitoring API
- B) A modular reference server architecture that OEMs use to build many accelerated server variants
- C) A GPU memory type
- D) An InfiniBand switch

<details><summary>Answer</summary>

**B.** DGX = NVIDIA's complete system. HGX = the GPU baseboard for OEMs. MGX = a modular server reference design.
</details>

**Q31 (2.7).** Which network carries GPU-to-GPU traffic between nodes during distributed training?
- A) Out-of-band management network
- B) Building Wi-Fi
- C) Compute (east-west) fabric, using InfiniBand or RoCE Ethernet
- D) In-band management network

<details><summary>Answer</summary>

**C.** The compute fabric is the high-bandwidth, low-latency network (typically one 400–800 Gb/s NIC per GPU). → [F05 §4](../00-fundamentals/05-networking-for-ai.md#4-the-four-networks-of-an-ai-cluster)
</details>

**Q32 (2.7).** What is the out-of-band (OOB) management network used for?
- A) Customer inference traffic
- B) Reaching BMCs (IPMI/Redfish) for power control, console and firmware, even when the OS is down
- C) Training traffic
- D) Storage I/O

<details><summary>Answer</summary>

**B.** OOB is a separate, low-bandwidth network so administrators can recover and manage nodes independently of the host OS and data networks.
</details>

**Q33 (2.8).** Which statement correctly compares InfiniBand and Ethernet for AI fabrics?
- A) InfiniBand can't be used for AI
- B) InfiniBand has native credit-based lossless flow control and RDMA; Ethernet needs RoCE with congestion controls (PFC/ECN) for lossless RDMA
- C) Neither supports RDMA
- D) Ethernet is natively lossless; InfiniBand needs PFC

<details><summary>Answer</summary>

**B.** Both can run high-performance AI fabrics. IB is purpose-built (subnet manager, SHARP). Ethernet uses RoCE v2 plus congestion control (e.g. Spectrum-X adaptive routing). → [AIIO 2.7–2.9](02-ai-infrastructure/04-networking-for-ai-workloads.md)
</details>

**Q34 (2.8).** What is NVIDIA Spectrum-X?
- A) An Ethernet networking platform for AI that combines Spectrum-4 switches and BlueField-3 SuperNICs, with adaptive routing and congestion control
- B) An InfiniBand switch family
- C) A storage file system
- D) A GPU architecture

<details><summary>Answer</summary>

**A.** Spectrum-X brings InfiniBand-like performance features to Ethernet for multi-tenant AI clouds.
</details>

**Q35 (2.9).** What does GPUDirect RDMA allow?
- A) Storage to be encrypted
- B) GPUs to share one power supply
- C) A network adapter to read and write GPU memory directly, avoiding copies through host memory
- D) The CPU to run CUDA kernels

<details><summary>Answer</summary>

**C.** It cuts latency and CPU load for inter-node GPU communication. NCCL uses it automatically when available.
</details>

**Q36 (2.9).** What is SHARP in InfiniBand networks?
- A) A cable type
- B) A firmware update tool
- C) A GPU sharing method
- D) In-network computing: switches perform reduction operations, so less data crosses the network

<details><summary>Answer</summary>

**D.** SHARP (Scalable Hierarchical Aggregation and Reduction Protocol) offloads all-reduce work into Quantum switches. NVLink SHARP (NVLS) does the same inside NVSwitch.
</details>

**Q37 (2.7).** What does a "rail-optimised" network topology mean?
- A) GPU/NIC *n* in every node connects to the same leaf switch (rail *n*), which minimises hops for collectives
- B) All NICs connect to one switch
- C) The network uses train-style ring cabling
- D) The management network is merged with compute

<details><summary>Answer</summary>

**A.** Rails line up same-index GPUs across nodes. Combined with NVLink inside the node, NCCL traffic stays mostly one hop away.
</details>

**Q38 (2.10).** What is the primary role of a BlueField DPU?
- A) Rendering graphics
- B) Cooling the server
- C) Replacing GPUs for training
- D) Offloading, accelerating and isolating infrastructure tasks (networking, storage, security) from the host CPU

<details><summary>Answer</summary>

**D.** A DPU runs infrastructure services on its own Arm cores and accelerators, freeing host CPU cycles and creating a security boundary (zero trust, multi-tenancy). → [AIIO 2.10](02-ai-infrastructure/05-dpu.md)
</details>

**Q39 (2.10).** Developers program BlueField DPUs using:
- A) NeMo
- B) Slurm
- C) cuDNN
- D) DOCA

<details><summary>Answer</summary>

**D.** DOCA is the SDK and runtime framework for BlueField DPUs and SuperNICs.
</details>

**Q40 (2.6).** How is Power Usage Effectiveness (PUE) defined?
- A) Total facility power ÷ IT equipment power
- B) Cooling power ÷ IT power
- C) GPU power ÷ CPU power
- D) IT power ÷ total facility power

<details><summary>Answer</summary>

**A.** 1.0 would mean all power goes to IT. Lower is better, and PUE can never be below 1.0. → [AIIO 2.3/2.6](02-ai-infrastructure/02-power-cooling-facilities.md)
</details>

**Q41 (2.6).** A site has 2 MW of IT load and a PUE of 1.25. What is the total facility power?
- A) 1.6 MW
- B) 2.0 MW
- C) 2.5 MW
- D) 3.25 MW

<details><summary>Answer</summary>

**C.** 2 MW × 1.25 = 2.5 MW. 0.5 MW goes to cooling, power conversion losses and so on.
</details>

**Q42 (2.3).** Why is direct liquid cooling increasingly required for AI racks?
- A) GPUs no longer produce heat
- B) Air cooling is banned
- C) Rack densities of tens to 100+ kW exceed what air can practically remove; liquid carries far more heat per volume
- D) Liquid is cheaper than air

<details><summary>Answer</summary>

**C.** Water's volumetric heat capacity is ~3,500× that of air. NVL72-class racks (~120+ kW) are designed for direct-to-chip liquid cooling. → 🧪 [Lab 09](../labs/lab-09-power-thermal-telemetry.md)
</details>

**Q43 (2.3).** A GPU under full load shows `SW Power Cap` as a clock event reason. What does that most likely mean?
- A) The network is congested
- B) The GPU has failed
- C) Normal behaviour: the GPU is holding its power limit and adjusting clocks to stay inside it
- D) The driver is missing

<details><summary>Answer</summary>

**C.** Full-load GPUs normally run at their power limit. Investigate only if the limit is set lower than intended or performance is unexpectedly low.
</details>

**Q44 (2.4).** Which is a typical advantage of cloud GPUs over on-premises?
- A) No data transfer costs
- B) Full physical control of the hardware
- C) Lowest cost at sustained 100% utilisation over five years
- D) Elastic capacity, no upfront capital spend and quick access to new GPU generations

<details><summary>Answer</summary>

**D.** Cloud = OpEx and elasticity. On-prem often wins on cost at high, sustained utilisation and for data sovereignty or gravity. → [AIIO 2.4](02-ai-infrastructure/03-on-prem-vs-cloud.md)
</details>

**Q45 (2.4).** A bank must keep training data inside its own data centre for regulatory reasons and expects GPUs to be busy around the clock for three years. What is the most suitable approach?
- A) Laptop GPUs
- B) On-premises (or a dedicated, sovereign) AI infrastructure
- C) Spot instances in a public cloud region abroad
- D) Time-slicing on a single shared GPU

<details><summary>Answer</summary>

**B.** Sovereignty plus sustained high utilisation favours on-prem or dedicated capacity, possibly with cloud for bursts (hybrid).
</details>

**Q46 (2.1).** Why do large training clusters use parallel file systems or high-performance storage?
- A) To store the BIOS
- B) To reduce network cabling
- C) To deliver high aggregate throughput to many GPUs at once and to write checkpoints quickly
- D) Because GPUs can't use local disks

<details><summary>Answer</summary>

**C.** Thousands of GPUs read data at the same time, and periodic checkpoints of huge models must finish quickly to limit lost time. → [F06](../00-fundamentals/06-storage-for-ai.md)
</details>

**Q47 (2.9).** What does GPUDirect Storage provide?
- A) A backup service
- B) A direct DMA path between storage (local or remote NVMe) and GPU memory, bypassing a CPU bounce buffer
- C) A GPU-attached hard drive
- D) Storage encryption at rest

<details><summary>Answer</summary>

**B.** GDS raises I/O bandwidth and lowers CPU usage for data loading and checkpointing.
</details>

---

## Domain 3: AI Operations (Q48–Q60)

**Q48 (3.3).** `nvidia-smi` shows 100% GPU utilisation, but the job is slow and power draw is low. Which metric best shows how much of the GPU is actually busy?
- A) DCGM SM activity / occupancy (and Tensor activity)
- B) Fan speed
- C) PCIe link width
- D) Driver version

<details><summary>Answer</summary>

**A.** GPU-Util only means "a kernel was running". SM_ACTIVE, SM_OCCUPANCY and TENSOR_ACTIVE show real usage. → 🧪 [Lab 04](../labs/lab-04-gpu-monitoring-dcgm.md)
</details>

**Q49 (3.3).** XID 79 in the kernel log means:
- A) The application divided by zero
- B) The driver was upgraded successfully
- C) MIG mode is enabled
- D) The GPU has fallen off the bus (stopped responding on PCIe)

<details><summary>Answer</summary>

**D.** It points to hardware, PCIe, power or thermal problems. Drain the node, collect logs (`nvidia-bug-report.sh`), run diagnostics, and RMA if it repeats. → [AIIO 3.3](03-ai-operations/03-gpu-monitoring.md)
</details>

**Q50 (3.1).** What is NVIDIA DCGM mainly used for?
- A) Compiling CUDA code
- B) Health monitoring, diagnostics, telemetry and policy management of data-centre GPUs at scale
- C) Network routing
- D) Training models

<details><summary>Answer</summary>

**B.** DCGM is the fleet GPU management layer. dcgm-exporter feeds its metrics to Prometheus/Grafana. → [AIIO 3.1](03-ai-operations/01-management-and-monitoring.md)
</details>

**Q51 (3.1).** Which `dcgmi diag` level fits a quick sanity check before every job?
- A) `-r 3`
- B) Diagnostics should never be run on production nodes
- C) `-r 4`
- D) `-r 1`

<details><summary>Answer</summary>

**D.** Level 1 takes seconds. Levels 3/4 are long stress tests for burn-in or acceptance.
</details>

**Q52 (3.2).** In Kubernetes, which component advertises GPUs as schedulable resources (`nvidia.com/gpu`)?
- A) kube-proxy
- B) etcd
- C) The NVIDIA device plugin
- D) CoreDNS

<details><summary>Answer</summary>

**C.** The device plugin registers GPUs with the kubelet. Pods request them under `resources.limits`. → 🧪 [Lab 05](../labs/lab-05-kubernetes-gpu-operator.md)
</details>

**Q53 (3.2).** What does the NVIDIA GPU Operator automate?
- A) Model training code
- B) Only the GPU driver
- C) Deploying and managing the GPU software stack on Kubernetes: driver, container toolkit, device plugin, GPU Feature Discovery, DCGM exporter and MIG manager
- D) Data-centre cooling

<details><summary>Answer</summary>

**C.** It manages the whole GPU node stack through a ClusterPolicy custom resource.
</details>

**Q54 (3.2).** How do you request two GPUs for a Slurm job?
- A) `--gres=gpu:2` (or `--gpus=2`)
- B) `--gpu-count=two`
- C) `--mem=2G`
- D) `--nodes=2`

<details><summary>Answer</summary>

**A.** GPUs are generic resources (GRES) in Slurm. `--nodes=2` requests two nodes, not two GPUs. → 🧪 [Lab 06](../labs/lab-06-slurm-scheduling.md)
</details>

**Q55 (3.2).** Which scheduler is traditionally preferred for large multi-node batch training jobs that need all nodes to start together (gang scheduling)?
- A) Slurm
- B) systemd
- C) A load balancer
- D) cron

<details><summary>Answer</summary>

**A.** Slurm natively gang-schedules multi-node jobs and is topology-aware. Kubernetes needs add-ons (Kueue, Volcano, Run:ai) for this. → [AIIO 3.2](03-ai-operations/02-orchestration-and-scheduling.md)
</details>

**Q56 (3.2).** Before replacing a faulty GPU in a Slurm cluster, what should the operator do first?
- A) Delete the partition
- B) Restart slurmctld
- C) Power off the node immediately, even with jobs running
- D) Drain the node so running jobs finish and no new jobs start

<details><summary>Answer</summary>

**D.** `scontrol update nodename=<n> state=drain reason="..."` is the standard first step before maintenance.
</details>

**Q57 (3.4).** Which technology provides hardware-isolated partitions of one GPU, each with dedicated memory and compute?
- A) PCIe bifurcation
- B) Multi-Instance GPU (MIG)
- C) Time-slicing
- D) CUDA streams

<details><summary>Answer</summary>

**B.** MIG splits A100/H100/B200-class GPUs into up to 7 isolated instances. → [AIIO 3.4](03-ai-operations/04-virtualization.md)
</details>

**Q58 (3.4).** What is the main limitation of GPU time-slicing in Kubernetes?
- A) It disables CUDA
- B) There is no memory or fault isolation between workloads sharing the GPU
- C) It needs InfiniBand
- D) It only works on A100

<details><summary>Answer</summary>

**B.** Pods take turns on the same GPU and share its memory. One pod can exhaust the memory or affect the others. → 🧪 [Lab 05](../labs/lab-05-kubernetes-gpu-operator.md)
</details>

**Q59 (3.4).** An organisation wants to share GPUs among many virtual machines on a hypervisor, with per-VM memory limits. Which solution fits?
- A) GPU Feature Discovery
- B) NVIDIA vGPU software
- C) NCCL
- D) Fabric Manager

<details><summary>Answer</summary>

**B.** vGPU (licensed) presents virtual GPUs to VMs. MIG-backed vGPU adds hardware isolation on supported GPUs.
</details>

**Q60 (3.3).** Twelve nodes in the same row report `HW Thermal Slowdown` at the same time. What is the most likely area to investigate first?
- A) The row's cooling path (CDU, supply temperature, airflow or containment)
- B) The users' laptops
- C) Each node's DNS settings
- D) The application code on each node

<details><summary>Answer</summary>

**A.** Many nodes in one physical location points to a shared facility cause. A single node would point to that node's hardware. → 🧪 [Lab 10](../labs/lab-10-facility-tabletop-exercises.md)
</details>

---

## After the test
| Score | Next step |
|---|---|
| < 70% | Re-read the domain READMEs and notes for your weakest domain. Do the matching labs |
| 70–84% | Review every miss, then re-read the [cheatsheet](cheatsheet.md) traps. Retake in 3–4 days |
| ≥ 85% twice | Book the exam. Do a final review of the cheatsheet the night before |
