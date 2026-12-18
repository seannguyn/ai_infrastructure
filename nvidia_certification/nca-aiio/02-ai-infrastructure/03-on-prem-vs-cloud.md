# D2-03 · On-Prem vs Cloud AI Infrastructure

> **Exam:** NCA-AIIO · Domain 2 · Objective **2.4**
> **Course:** Unit 12.4 *AI in the Cloud Considerations*
> **Practical tie-in:** you are using *both* models. AWS (hyperscaler) and Nebius (AI-native "neocloud") in the labs are your cloud. A DGX in a colocation facility would be your on-prem option.

## What the exam wants
Articulate the **advantages, challenges and considerations** of on-premises, cloud and hybrid AI infrastructure, and recommend one for a scenario.

---

## The deployment spectrum

```mermaid
flowchart LR
  OP["On-prem<br/>own DC, own HW"] --> CO["Colocation<br/>own HW, rented space+power"]
  CO --> MS["Managed / dedicated<br/>(e.g. DGX SuperPOD as a service)"]
  MS --> NC["AI cloud / neocloud<br/>Nebius, CoreWeave, Lambda, DGX Cloud"]
  NC --> HS["Hyperscaler<br/>AWS, Azure, GCP, OCI"]
  OP -. "more control, CapEx" .-> HS
  HS -. "more elasticity, OpEx" .-> OP
```

## Advantages and challenges

| | **On-premises** | **Cloud** |
|---|---|---|
| **Cost model** | **CapEx**: large upfront purchase, depreciated over 3–5 years | **OpEx**: pay per hour; reserved or committed discounts; spot or preemptible |
| **Cost at high utilisation** | ✅ Usually cheaper per GPU-hour when utilisation is high and sustained | ❌ Expensive for 24×7 steady use at on-demand rates |
| **Cost at low or bursty utilisation** | ❌ Idle hardware still costs money | ✅ Pay only when used |
| **Time to capacity** | ❌ Long lead times for hardware, **power and facility** (months to years) | ✅ Minutes to weeks, subject to GPU availability and quota |
| **Elasticity** | ❌ Fixed capacity | ✅ Scale up and down, burst |
| **Control and customisation** | ✅ Full control of hardware, network topology, software, tuning | ❌ Limited to the provider's offerings (though AI clouds offer bare-metal-like access) |
| **Performance predictability** | ✅ Dedicated, known topology, no noisy neighbours | ⚠️ Varies; top AI clouds offer dedicated InfiniBand clusters |
| **Data gravity and sovereignty** | ✅ Data stays in your facility and jurisdiction | ⚠️ Regions, compliance and residency to check; **egress fees** to move data out |
| **Security and compliance** | ✅ Your controls end to end (but also your responsibility) | ⚠️ **Shared responsibility model**; provider certifications help |
| **Operations and skills** | ❌ You need facility, hardware, network and cluster-ops expertise | ✅ The provider handles hardware, facility and much of the platform |
| **Latest hardware** | ❌ Locked into what you bought until refresh | ✅ Access new GPUs as providers deploy them (often in short supply) |
| **Vendor lock-in** | Hardware vendor | Cloud provider services and APIs |
| **Power and cooling** | ❌ **Your problem**: often the hardest part for 100 kW racks | ✅ The provider's problem |

## Hybrid and multi-cloud
- **Hybrid:** steady base load on-prem (high utilisation), with **burst to the cloud** for peaks or experiments.
- Develop in the cloud and train at scale on-prem, or the reverse. Inference may run at the **edge** for latency or privacy.
- **Consistency enablers:** containers (NGC), Kubernetes, NVIDIA AI Enterprise (certified in clouds and on-prem), Run:ai across clusters, AI Workbench for portable development.
- **DGX Cloud** gives NVIDIA's DGX stack inside cloud partners, with the same software experience as on-prem DGX.

## TCO: what goes into the comparison
| On-prem cost items | Cloud cost items |
|---|---|
| Servers, GPUs, networking, storage | GPU instance hours (on-demand / reserved / spot) |
| Facility build or colocation fees | Storage (GB-month), IOPS or throughput tiers |
| Power (kWh × price × PUE) and cooling | **Data egress** and inter-region transfer |
| Software licences (NVAIE, BCM, OS) and support | Managed service premiums |
| Staff (facilities, ops, network, security) | Support plans |
| Depreciation and refresh (3–5 years) | Idle-but-reserved capacity |
| Spares, maintenance contracts | — |

**Break-even intuition:** the higher and steadier your utilisation, the stronger the case for owning. Bursty, uncertain or short-term needs favour the cloud. Many analyses put the crossover at sustained utilisation well above half the time, but the result depends heavily on pricing and discounts.

## Scenario drill
| Scenario | Recommendation | Why |
|---|---|---|
| Start-up validating a product idea and unsure about demand | **Cloud** | No CapEx, fast start, elastic |
| Bank with strict data residency, steady 24×7 training and inference | **On-prem or colocation** (maybe hybrid) | Sovereignty, high utilisation, control |
| Research lab with a one-off 3-week training run | **Cloud / AI cloud cluster** (reserved block) | Short duration; no hardware to strand |
| Enterprise with on-prem DGX at 95% utilisation and occasional peaks | **Hybrid**: burst to the cloud | Keep the base on-prem, rent the peaks |
| Factory needing real-time vision inference with intermittent connectivity | **Edge** (Jetson/IGX) + central training | Latency, offline operation |
| Company with no data center able to host 120 kW racks | **Cloud or colocation** with liquid-cooling-ready space | Facility constraints |

## 🎯 Traps
- "Cloud is always cheaper" or "on-prem is always cheaper" are both wrong. It depends on **utilisation, duration, scale and data movement**.
- Forgetting **egress costs** and **data gravity** in a cloud recommendation.
- Forgetting **power and facility lead times** in an on-prem recommendation, which is often the real bottleneck for AI.
- In the cloud, **security is shared**. The customer still owns data, identity and configuration.

## Check yourself
1. Name three advantages of cloud for AI workloads.
2. Name three advantages of on-prem.
3. What is "data gravity", and how does it affect the decision?
4. An organisation runs GPUs at 90% utilisation all year. Which model is likely cheaper over 4 years?
5. What does the shared responsibility model mean?

<details><summary>Answers</summary>

1. Any three: no upfront CapEx, elasticity and bursting, fast time to capacity, access to new hardware, no facility or power burden, managed services.
2. Any three: lower cost at high sustained utilisation, full control and customisation, data sovereignty, predictable performance and topology, no egress fees, security under your own control.
3. Large datasets are expensive and slow to move, so compute tends to go where the data already lives. Large on-prem data favours on-prem compute, or paying egress and transfer costs.
4. **On-prem (or a long-term reserved or colocation option)**, because high steady utilisation amortises the CapEx.
5. The provider secures the underlying infrastructure (facility, hardware, hypervisor). The customer secures their data, identities, access and workload configuration.
</details>
