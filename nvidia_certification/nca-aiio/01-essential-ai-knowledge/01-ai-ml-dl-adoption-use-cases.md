# D1-01 · AI vs ML vs DL, Drivers of Adoption, Use Cases

> **Exam:** NCA-AIIO · Domain 1 (38%) · Objectives **1.3, 1.4, 1.5**
> **Deep dive first:** [F01 AI/ML/DL foundations](../../00-fundamentals/01-ai-ml-dl-foundations.md) §1, §6, §7
> **Time:** 45 min after reading F01

## What the exam wants you to be able to do
- **1.3** Classify a described system as rule-based AI, classical ML or DL, and know that the categories nest.
- **1.4** Explain *why now*: data + compute (GPUs/CUDA) + algorithms (transformers) + software and access (frameworks, cloud, pretrained models) + investment.
- **1.5** Match industries to use cases, and recognise which NVIDIA platform serves each.

---

## 1.3 · AI vs ML vs DL: the must-know summary

| | AI | ML | DL |
|---|---|---|---|
| Scope | Broadest: any machine "intelligence" | Subset of AI that learns from data | Subset of ML using deep neural networks |
| Features | Hand-coded rules allowed | Hand-engineered features | **Learned automatically** from raw data |
| Data needs | Any | Moderate (thousands to millions of rows) | **Large** (millions to trillions of samples or tokens) |
| Compute | Low to high | CPU often fine; GPU (RAPIDS) speeds it up | **GPU essential** |
| Interpretability | Rules are transparent | Often interpretable (trees, linear) | Often a "black box" |
| Example | Rules engine for loan approval | XGBoost fraud score from hand-built features | CNN reading X-rays; LLM chatbot |

**Generative AI** is DL that *creates* content (text, images, code, video). **LLMs** are generative transformer models trained on huge text corpora.

### Classification drill
| Scenario | Answer |
|---|---|
| A thermostat follows "if temperature > 24 °C, turn on cooling" | Rule-based AI (no learning) |
| Linear regression predicts power demand from temperature and hour | ML |
| A model is trained on raw camera images to detect PPE on workers | DL (CNN or vision transformer) |
| An assistant drafts maintenance reports from technician notes | GenAI / LLM (DL) |
| k-means groups GPUs by telemetry pattern | ML (unsupervised) |
| A robot learns to grasp objects through rewards in simulation | Reinforcement learning (ML, often with DL) |

🎯 **Traps**
- "Deep learning requires less data than ML": **false**.
- "All AI is machine learning": **false**, because rule-based systems are AI too.
- "Neural networks are a type of classical ML algorithm": they belong to **deep learning**, which is a subset of ML.

---

## 1.4 · Why AI improved and spread so fast

```mermaid
flowchart LR
  D[Data explosion<br/>internet, mobile, sensors] --> X((Modern AI))
  C[Accelerated compute<br/>GPUs + CUDA, ~1000x in a decade] --> X
  A[Algorithms<br/>deep nets, transformers 2017] --> X
  S[Software & access<br/>PyTorch, pretrained models,<br/>cloud GPUs, NGC] --> X
  X --> V[Proven business value<br/>→ investment → more compute]
  V --> C
```

Five points to state in an exam answer:
1. **Data:** massive digital datasets (ImageNet 2009, web-scale text for LLMs).
2. **Compute:** GPUs made deep learning practical. **AlexNet (2012)** was trained on two GPUs, and each architecture since has brought large gains (Tensor Cores, FP8/FP4, NVLink).
3. **Algorithms:** ReLU, dropout, residual networks, and above all the **Transformer (2017)**, which parallelises well on GPUs and scales with data.
4. **Software ecosystem:** CUDA (2006), cuDNN, open-source frameworks, pretrained foundation models, NGC containers, cloud on-demand GPUs. These lowered the barrier to entry.
5. **Scaling laws and the flywheel:** bigger models plus more data plus more compute give predictably better results. That produces products (ChatGPT, Nov 2022), which bring revenue and investment, which buy more compute. NVIDIA adds **post-training** and **test-time (reasoning) scaling** as further compute drivers.

🎯 **Trap:** "AI adoption accelerated mainly because CPUs got faster" is wrong. The answer is **GPU-accelerated parallel computing**.

---

## 1.5 · Use cases and industries

| Industry | Example use cases | NVIDIA platform |
|---|---|---|
| Healthcare | Medical imaging, drug discovery, genomics | Clara, BioNeMo, Parabricks |
| Finance | Fraud detection, risk, document processing, trading | RAPIDS, Morpheus, NIM |
| Retail | Recommendations, demand forecasting, loss prevention | Merlin, Metropolis |
| Manufacturing | Visual inspection, predictive maintenance, digital twins | Metropolis, Omniverse, Isaac |
| Automotive | Autonomous driving, simulation | DRIVE, Omniverse, Cosmos |
| Telecom | AI-RAN, network optimisation, customer care | Aerial, NIM |
| Robotics / physical AI | Humanoids, warehouse robots | Isaac, GR00T, Cosmos, Jetson |
| Energy & climate | Grid optimisation, weather | Earth-2, PhysicsNeMo |
| Cybersecurity | Phishing and anomaly detection | Morpheus |
| Every industry | Chatbots, copilots, RAG over documents, speech agents | NeMo, NIM, Riva, AI Blueprints |

**AI workload families:** generative AI (LLM, image), computer vision, speech AI, recommender systems, data analytics and ML, simulation and digital twins, robotics, HPC + AI.

---

## Check yourself (exam style)

1. A retailer wants product recommendations from billions of interactions. Which NVIDIA framework is purpose-built for this?
   A) Riva  B) Merlin  C) Clara  D) Morpheus
2. Which statement best describes deep learning?
   A) Rules hand-coded by experts  B) A subset of ML using multi-layer neural networks that learn features automatically  C) A superset of AI  D) An ML algorithm that needs no training data
3. Which factor contributed most directly to the practicality of deep learning after 2012?
   A) Faster single-thread CPUs  B) GPU-accelerated parallel computing  C) Larger hard drives  D) 5G networks
4. A hospital wants AI-assisted radiology. Which platform fits?
   A) Clara  B) Isaac  C) DRIVE  D) Aerial
5. An analyst uses a random forest on engineered features to predict churn. This is:
   A) Deep learning  B) Rule-based AI  C) Machine learning  D) Generative AI

<details><summary>Answers</summary>

1. **B**: Merlin is NVIDIA's recommender framework.
2. **B**.
3. **B**: AlexNet on GPUs proved it.
4. **A**: Clara is the healthcare and medical imaging platform.
5. **C**: classical ML, not DL, because a human engineered the features.
</details>

## Going deeper 🚀
- How scaling laws translate into GPU-hours: [F01 §5](../../00-fundamentals/01-ai-ml-dl-foundations.md#5-back-of-envelope-math-deep-understanding)
- AI economics (tokens as product): [`../../../AIDataCenter.md`](../../../AIDataCenter.md)
