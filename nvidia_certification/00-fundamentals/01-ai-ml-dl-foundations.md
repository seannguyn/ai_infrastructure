# 01 · AI, ML & DL Foundations

> **Used by:** NCA-AIIO 1.2, 1.3, 1.4, 1.5, 1.7 · background for every other cert
> **Lab:** 🧪 [Lab 03 – Training vs Inference](../labs/lab-03-training-vs-inference.md)

## Learning objectives
- Explain how AI, ML, DL and generative AI relate, with an example of each.
- Explain how a neural network learns (forward pass → loss → backprop → update) and why that is matrix math.
- Contrast training and inference by compute, memory, latency, precision and hardware.
- Estimate the memory and compute a model needs from its parameter count.
- Explain why AI improved so quickly after 2012, and again after 2022.
- Walk through the AI lifecycle from raw data to a monitored production model.

---

## 1. The nesting: AI ⊃ ML ⊃ DL ⊃ GenAI

```mermaid
flowchart TB
  subgraph AI["Artificial Intelligence: machines doing tasks that need 'intelligence'"]
    R[Rule-based / expert systems<br/>if-then logic written by humans]
    subgraph ML["Machine Learning: learn patterns from data instead of hand-written rules"]
      C[Classical ML<br/>linear/logistic regression, decision trees,<br/>random forest, XGBoost, SVM, k-means]
      subgraph DL["Deep Learning: many-layer neural networks learn their own features"]
        CNN[CNNs: vision]
        TR[Transformers: language, vision, audio]
        subgraph GEN["Generative AI: creates new content"]
          LLM[LLMs: GPT, Llama, Nemotron]
          DIF[Diffusion: images and video]
        end
      end
    end
  end
```

| Term | One-line definition | Example | Who writes the "rules"? |
|---|---|---|---|
| **AI** | Any technique that lets a computer mimic intelligent behaviour | Chess engine, spam filter, ChatGPT | Anyone or anything |
| **Rule-based AI** | Logic coded explicitly by humans | "If the email contains 'lottery', mark it as spam" | Humans |
| **Machine learning** | Algorithms that learn a mapping from data | Predict house prices from size and location | Learned from data, with **features chosen by humans** |
| **Deep learning** | ML using neural networks with many layers | Recognise cats in photos from raw pixels | Learned from data, **features learned too** |
| **Generative AI** | DL models that generate new data | Write an email, create an image | Learned from massive data |

🎯 **Exam trap:** "Deep learning is a subset of ML, which is a subset of AI." The reverse ordering is always wrong.
The key difference between classical ML and DL is **feature engineering**. In classical ML a human designs the features, for example "number of rooms". DL learns features automatically from raw data, but it needs far more data and compute. That is why DL needs GPUs.

### Types of machine learning

| Type | Learns from | Typical task | Example |
|---|---|---|---|
| **Supervised** | Labelled examples (input → correct answer) | Classification, regression | Fraud / not fraud, price prediction |
| **Unsupervised** | Unlabelled data | Clustering, dimensionality reduction, anomaly detection | Customer segmentation |
| **Self-supervised** | Labels created from the data itself, e.g. "predict the next word" | Pre-training foundation models | LLM pre-training |
| **Reinforcement learning (RL)** | Rewards from an environment | Control, games, alignment | Robotics, RLHF for chatbots |

---

## 2. How a neural network learns

A **neuron** computes `output = activation(w·x + b)`. That is a weighted sum of its inputs plus a bias, passed through a non-linear function such as ReLU or GELU.
A **layer** is many neurons computed at once, so it is a **matrix multiplication**: `Y = activation(X·W + b)`.
The **parameters** are all the weights and biases together. A "70B model" has 70 billion of them.

### The training loop

```mermaid
flowchart LR
  D[Batch of data] --> F[Forward pass<br/>compute predictions]
  F --> L[Loss<br/>how wrong were we?]
  L --> B[Backward pass<br/>backpropagation computes<br/>gradient for every weight]
  B --> U[Optimizer step<br/>w = w − lr × gradient]
  U --> D
```

| Term | Meaning |
|---|---|
| **Batch / batch size** | The number of samples processed before one weight update |
| **Iteration / step** | One forward + backward + update |
| **Epoch** | One full pass over the training dataset |
| **Learning rate (lr)** | The size of each update step |
| **Optimizer** | The algorithm that applies the gradients: SGD, Adam/AdamW |
| **Loss function** | Measures error: cross-entropy for classification, MSE for regression |
| **Overfitting** | Memorising the training data. You detect it with a held-out **validation** set |
| **Hyperparameters** | Settings you choose rather than learn: lr, batch size, number of layers |

**Why this is GPU work:** the forward and backward passes are dominated by **matrix multiplications (GEMMs)**, millions of independent multiply-adds. A GPU has thousands of cores and Tensor Cores built for exactly this (→ [02](02-compute-architecture-cpu-gpu.md)). The backward pass costs about **2× the forward pass**, so one training step is about **3× the compute of an inference forward pass**.

---

## 3. Key model architectures

| Architecture | Idea | Used for | Notes |
|---|---|---|---|
| **MLP** (multi-layer perceptron) | Stacked fully connected layers | Tabular data, building block in transformers | Simplest neural network |
| **CNN** (convolutional) | Small filters slide over an image and detect local patterns | Image classification, detection, medical imaging | AlexNet (2012) and ResNet (2015) |
| **RNN / LSTM** | Processes a sequence one step at a time and keeps state | Older speech and text models | Hard to parallelise, so transformers replaced it |
| **Transformer** | **Self-attention**: every token looks at every other token in parallel | LLMs, vision transformers, speech | *"Attention Is All You Need"* (2017). Very parallel, so it suits GPUs |
| **Diffusion** | Learns to remove noise step by step | Image and video generation | Stable Diffusion, NVIDIA Cosmos (world models) |
| **Mixture of Experts (MoE)** | Many "expert" sub-networks, with a router that activates a few per token | Large efficient LLMs | Huge total parameters but small active parameters. Creates **all-to-all** network traffic (→ [05](05-networking-for-ai.md)) |

### LLM vocabulary you must know
- **Token:** a chunk of text, roughly ¾ of an English word. Models read and write tokens, and providers bill per million tokens.
- **Context window:** the maximum number of tokens the model can attend to at once.
- **Pre-training:** self-supervised learning on trillions of tokens. This produces a **foundation model**.
- **Fine-tuning:** further training on task-specific data. Variants include **SFT** (supervised fine-tuning), **RLHF/DPO** (alignment with human preferences) and **PEFT/LoRA** (training small adapter matrices instead of all the weights, which is cheap).
- **RAG (retrieval-augmented generation):** fetch relevant documents from a vector database and put them in the prompt. This adds knowledge without retraining.
- **Agentic AI:** LLMs that plan and call tools or APIs over several steps.
- **Reasoning / test-time compute:** the model "thinks" longer by generating more tokens before it answers. This puts more compute into inference.

---

## 4. Training vs inference (the most-tested comparison)

| Dimension | **Training** | **Inference** |
|---|---|---|
| Goal | Learn the weights | Use the weights to make predictions |
| Compute pattern | Forward + backward + optimizer, repeated for weeks | Forward pass only, for each request |
| Compute intensity | Extremely high, sustained near 100% | Varies with traffic (daily peaks and quiet periods) |
| Memory per GPU | Weights + gradients + optimizer states + activations (about **16–20 bytes per parameter** before activations) | Weights + **KV cache** (about **2 bytes per parameter** at FP16/BF16, less when quantized) |
| Precision | Mixed precision: BF16/FP16 with FP32 master weights, FP8 on Hopper/Blackwell | FP16/BF16, **FP8, INT8, INT4, FP4** (quantized) |
| Key metric | Time-to-train, throughput (samples or tokens per second), MFU | **Latency** (TTFT, inter-token latency), **throughput** (tokens/s), cost per token |
| Scale | Thousands of GPUs as **one job**. Needs tightly coupled, high-bandwidth, low-latency fabric | One to a few GPUs per model **replica**. Scale out by adding replicas behind a load balancer |
| Network | East-west GPU-to-GPU traffic is critical (all-reduce) | North-south user traffic. Large models still need NVLink for tensor parallelism |
| Storage | High read throughput for datasets, burst writes for **checkpoints** | Fast model loading. Low storage need otherwise |
| Failure impact | One GPU failure can stall the whole job, so you restart from a checkpoint | One replica fails and the others serve the traffic |
| Typical hardware | DGX/HGX B200/H100, GB200 NVL72, InfiniBand | H100/H200/B200 for big LLMs; L40S/L4 for smaller models and video; edge (Jetson) |
| Where it runs | Data center or cloud | Data center, cloud, edge, device |

### Inference has two phases (important for LLMs)
1. **Prefill:** process the whole prompt in parallel. This phase is **compute-bound**, and it sets the **time to first token (TTFT)**.
2. **Decode:** generate one token at a time, re-reading all the weights each step. This phase is **memory-bandwidth-bound**, and it sets the **inter-token latency (ITL/TPOT)**.

This is why memory bandwidth (HBM) matters so much for inference. It is also why NVIDIA Dynamo can split ("disaggregate") prefill and decode onto different GPUs (→ [04](04-nvidia-software-stack.md)).

**KV cache:** during decoding, the model stores the attention keys and values of earlier tokens so it doesn't recompute them. The cache grows with context length × batch size, and it can be larger than the model weights.

**The latency vs throughput trade-off:** batching many requests together raises GPU utilisation and total tokens per second, but each user waits a little longer. Inference servers use **continuous (in-flight) batching** to balance the two.

**Inference optimisations:** quantization (FP8/INT4/FP4), batching, KV-cache reuse, speculative decoding, distillation (a small model learns from a big one), pruning and sparsity, and compilation (TensorRT/TensorRT-LLM).

---

## 5. Back-of-envelope math (deep understanding)

### Memory
| Use | Bytes per parameter | 7B model | 70B model |
|---|---|---|---|
| Inference FP16/BF16 weights | 2 | 14 GB | 140 GB → won't fit on one 80 GB GPU |
| Inference FP8 / INT8 | 1 | 7 GB | 70 GB |
| Inference INT4 / FP4 | 0.5 | 3.5 GB | 35 GB |
| Full training, Adam, mixed precision* | ~16 | 112 GB | 1.12 TB → needs many GPUs |

\*2 bytes BF16 weights + 2 bytes gradients + 12 bytes optimizer state (4-byte FP32 master copy, 4-byte momentum, 4-byte variance). Activations come on top of that.
Add **KV cache** for inference and **activations** for training. That is why a 70B model at FP16 needs at least 2× H100 80 GB, or one H200 141 GB with little room left for the KV cache.

### Compute
- **Training FLOPs ≈ 6 × N × D**, where N is parameters and D is training tokens.
  Example: a 70B model on 15T tokens needs 6 × 70e9 × 15e12 ≈ **6.3 × 10²⁴ FLOPs**. One H100 delivers about 1,000 TFLOPS dense BF16 and realistically runs at about 40% utilisation (MFU). That gives 6.3e24 / 4e14 ≈ 1.6e10 GPU-seconds ≈ **4.4 million GPU-hours**. Meta reported about 6.4M for Llama 3 70B, so this estimate is the right order of magnitude.
- **Inference FLOPs ≈ 2 × N per generated token.** A 70B model needs about 140 GFLOPs per token.

### Scaling laws
- **Kaplan et al. (2020):** loss falls predictably as a power law when you add parameters, data and compute.
- **Chinchilla (2022):** the compute-optimal recipe is about **20 training tokens per parameter**. Modern models train far beyond that, because a smaller model trained longer is cheaper to serve.
- NVIDIA describes **three scaling laws** that drive demand for compute:
  1. **Pre-training scaling:** bigger models and more data.
  2. **Post-training scaling:** fine-tuning, RLHF, synthetic data.
  3. **Test-time scaling ("long thinking"):** reasoning models spend more compute per answer.

  Together they mean **inference demand is exploding**, which is a key AIIO talking point.

---

## 6. Why AI took off (AIIO 1.4)

Four forces came together:

| Force | What changed | Milestones |
|---|---|---|
| **Data** | The internet, smartphones, sensors and digitisation produced huge labelled and unlabelled datasets | ImageNet (2009): 14M labelled images |
| **Compute** | GPUs and **CUDA (2006)** made parallel compute cheap. Each GPU generation brought big gains, and NVIDIA claims roughly a **1,000× increase in AI compute per GPU over about 8 years** | **AlexNet (2012)** trained on 2 consumer GPUs and won ImageNet by a wide margin, which started the DL boom |
| **Algorithms** | Better activations (ReLU), normalisation, residual connections and, above all, the **Transformer (2017)** | ResNet (2015), BERT (2018), GPT-3 (2020) |
| **Software & access** | Open-source frameworks (TensorFlow 2015, PyTorch 2016), pretrained models (Hugging Face, NGC), cloud GPUs on demand, MLOps tooling | ChatGPT (Nov 2022) brought mass adoption |

Other accelerants include investment (hyperscaler capex), enterprise ROI, open-weight models (Llama, Nemotron), and the **"AI factory"** framing: data centers that turn electricity into tokens (→ [09](09-ai-factory-and-facilities.md)).

---

## 7. AI use cases by industry (AIIO 1.5)

| Industry | Use cases | NVIDIA platform(s) |
|---|---|---|
| Healthcare & life sciences | Medical imaging, drug discovery, genomics | **Clara**, BioNeMo, Parabricks |
| Financial services | Fraud detection, risk modelling, algorithmic trading, document AI | RAPIDS, Morpheus, NIM |
| Retail & e-commerce | Recommender systems, demand forecasting, store analytics | **Merlin**, Metropolis |
| Manufacturing | Visual inspection, predictive maintenance, digital twins | **Omniverse**, Metropolis, Isaac |
| Automotive & transport | Autonomous driving, simulation, logistics routing | **DRIVE**, Cosmos, cuOpt |
| Telecom | 5G/6G RAN signal processing, network optimisation | **Aerial** |
| Robotics | Perception, manipulation, simulation-trained robots | **Isaac**, Cosmos, Jetson |
| Media & entertainment | Content generation, rendering, video effects | Omniverse, RTX |
| Public sector & science | Climate and weather, HPC simulation | **Earth-2**, Modulus/PhysicsNeMo |
| Cybersecurity | Anomaly and phishing detection | **Morpheus** |
| Customer service (every industry) | Chatbots, voice agents, RAG over internal documents | **Riva** (speech), NeMo, NIM, AI Blueprints |

Recognise the pattern: **perception** (vision, speech), **prediction** (fraud, maintenance), **generation** (text, code, images), **simulation** (digital twins) and **recommendation**.

---

## 8. The AI lifecycle (AIIO 1.7)

```mermaid
flowchart LR
  A[1 Data collection<br/>& ingestion] --> B[2 Data prep<br/>clean, label, curate]
  B --> C[3 Model development<br/>train / fine-tune]
  C --> D[4 Evaluation<br/>accuracy, bias, safety]
  D --> E[5 Optimisation<br/>quantize, compile]
  E --> F[6 Deployment<br/>serve as API]
  F --> G[7 Monitoring<br/>drift, latency, cost]
  G -->|retrain| A
```

| Stage | Example NVIDIA / open tools |
|---|---|
| Data prep | **RAPIDS** (cuDF, GPU pandas), **NeMo Curator**, DALI (data loading) |
| Training / fine-tuning | PyTorch, JAX, **NeMo** framework, Megatron-LM, NGC containers |
| Experiment tracking & MLOps | MLflow, Kubeflow, Weights & Biases, Run:ai |
| Evaluation & guardrails | NeMo Evaluator, **NeMo Guardrails** |
| Optimisation | **TensorRT**, **TensorRT-LLM**, Model Optimizer (quantization) |
| Deployment | **Triton Inference Server (Dynamo-Triton)**, **NVIDIA Dynamo**, **NIM** microservices |
| Orchestration & monitoring | Kubernetes + **GPU Operator**, Slurm, **DCGM**, Prometheus/Grafana |
| Packaging & licensing | **NGC** catalog, **NVIDIA AI Enterprise** |

**MLOps** applies DevOps practices (CI/CD, versioning, monitoring) to models. It versions **data + code + model** together.

---

## Check yourself

1. A bank uses a gradient-boosted tree on hand-built features to flag fraud. Is it AI, ML or DL?
2. Why does an LLM's decode phase care more about memory bandwidth than FLOPS?
3. Roughly how much GPU memory do the weights of a 13B model need at FP16? And at INT4?
4. Name the four forces behind the AI boom and one milestone for each.
5. Why is a training job more sensitive to a single GPU failure than an inference service?

<details><summary>Answers</summary>

1. **ML**, because a human engineered the features. It is not deep learning. (It is still AI.)
2. Each new token needs every weight read from HBM but does very little math per byte, so the phase has low arithmetic intensity and is memory-bound.
3. 13B × 2 bytes ≈ **26 GB**. At INT4, 13B × 0.5 ≈ **6.5 GB**. Both exclude the KV cache.
4. Data (ImageNet), compute (CUDA / AlexNet on GPUs), algorithms (the Transformer), software and access (PyTorch, cloud, ChatGPT).
5. Training is one tightly coupled job that synchronises gradients every step, so one slow or dead GPU stalls all of them and you restart from the last checkpoint. Inference replicas are independent.
</details>

## 🚀 Going deeper (pro level)
- Parallelism strategies (data, tensor, pipeline, expert, sequence) are in [05 Networking](05-networking-for-ai.md#7-parallelism--why-the-network-matters) and in the AIIO note [Hardware & scaling](../nca-aiio/02-ai-infrastructure/01-hardware-requirements-and-scaling.md).
- MFU (model FLOPs utilisation) is the ratio of achieved to peak FLOPS. Well-tuned large training runs reach about 35–55%.

## References
- NVIDIA blog, *What's the Difference Between AI, ML and DL?*: https://blogs.nvidia.com/blog/whats-difference-artificial-intelligence-machine-learning-deep-learning-ai/
- NVIDIA blog, *What Are Large Language Models Used For?*: https://blogs.nvidia.com/blog/what-are-large-language-models-used-for/
- IBM, *What is machine learning?*: https://www.ibm.com/topics/machine-learning
- NVIDIA, *AI inference*: https://developer.nvidia.com/topics/ai/ai-inference
- Vaswani et al., *Attention Is All You Need* (2017): https://arxiv.org/abs/1706.03762
