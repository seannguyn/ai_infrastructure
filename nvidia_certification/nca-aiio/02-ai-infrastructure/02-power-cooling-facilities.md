# D2-02 · Power, Cooling & Facility Requirements

> **Exam:** NCA-AIIO · Domain 2 · Objectives **2.3, 2.6**
> **Deep dive first:** [F07 Electrical](../../00-fundamentals/07-electrical-power-fundamentals.md) · [F08 Cooling](../../00-fundamentals/08-cooling-thermal-fundamentals.md) · [F09 AI factory & facilities](../../00-fundamentals/09-ai-factory-and-facilities.md)
> **Lab:** 🧪 [Lab 09 – Power & thermal telemetry](../../labs/lab-09-power-thermal-telemetry.md)
> **Overlap:** this is a mini version of **NCA-APC**. Learn it once and use it for both exams.

## What the exam wants
- **2.3** Key concepts and **high-level specifications** of power and cooling for AI data centers: kW per GPU, node and rack; air vs liquid; PUE; energy efficiency.
- **2.6** The **facility requirements** for hosting AI infrastructure.

---

## 2.3 · Power: numbers to know

| Level | Typical power |
|---|---|
| H100 SXM GPU | up to **700 W** |
| B200 GPU | ~**1,000 W** (Blackwell Ultra ~1,400 W) |
| GB200 superchip (1 Grace + 2 Blackwell) | ~2.7 kW |
| **DGX H100** (8 GPUs) | **~10.2 kW max** |
| **DGX B200** | **~14.3 kW max** |
| Legacy enterprise rack | 5–15 kW |
| Air-cooled AI rack (e.g. 4× DGX H100) | ~40 kW |
| **GB200 NVL72 rack** | **~120–132 kW, liquid cooled** |
| AI data center | tens of MW to **GW** campuses |

Key concepts:
- **Power (kW) vs energy (kWh):** facilities are designed around peak **power**, and the bill is for **energy**.
- **Power path:** utility → switchgear → UPS (+ batteries) / generator → PDU / busway → rack PDU → PSU → GPU.
- **Redundancy:** N+1 and 2N (A/B feeds). Each feed in a 2N design must carry the full load, so usable capacity is half the installed capacity.
- **High density increases current per rack.** That means bigger circuits, busway, three-phase power and 48–54 V DC busbars in the rack.
- **Power capping** (`nvidia-smi -pl`, DCGM, DPS) fits more GPUs within a fixed power budget for a small loss of performance.
- **Synchronous load swings** from training can stress UPS units and generators.

## 2.3 · Cooling: concepts to know
- **All IT power becomes heat**, so cooling capacity must equal IT load (plus margin).
- **Air cooling** uses hot/cold aisles, containment and CRAH/CRAC units. It is practical up to about **15–20 kW per rack** (up to ~40 kW with containment or rear-door heat exchangers).
- **Direct liquid cooling (DLC)** uses cold plates on GPUs and CPUs, **CDUs**, and secondary (TCS) and primary (FWS) loops. It is **required for ~100 kW+ racks** (GB200/GB300 NVL72).
- **Immersion:** servers are submerged in dielectric fluid. Niche.
- **Heat rejection:** chillers (energy), cooling towers (water), dry coolers (no water; limited by ambient temperature). **Warm-water** DLC enables chiller-free operation.
- **ASHRAE** recommended inlet air temperature is **18–27 °C**.

## 2.3 · Efficiency metrics
| Metric | Definition | Typical value |
|---|---|---|
| **PUE** | Total facility power ÷ IT power | 1.1–1.2 hyperscale / AI-optimised; 1.5–2.0 legacy |
| **WUE** | Litres of water ÷ IT kWh | Lower is better |
| **Performance per watt** | e.g. tokens/s per W, FLOPS per W | The key AI factory economic metric, since power is the limit |

**Energy-efficient computing (course Units 10–11):**
- **Accelerated computing** completes the same work with far less energy than CPU-only systems. That is NVIDIA's core efficiency argument: run in less time at higher power and use less total energy.
- Each GPU generation improves performance per watt dramatically, through lower precision (FP8/FP4), more efficient Tensor Cores and NVLink.
- Liquid cooling reduces fan power and enables warm-water cooling, which lowers PUE.
- Software matters too: right-size jobs, raise utilisation (avoid idle GPUs), and use power capping and scheduling.

### Quick PUE calculation
If IT load is 20 MW and PUE is 1.3, total facility power = 20 × 1.3 = **26 MW**, so 6 MW goes to cooling, losses and lighting.

---

## 2.6 · Facility requirements checklist

| Category | Requirements |
|---|---|
| **Power** | MW available now and in future, **kW per rack** (40–140 kW for AI), redundancy (N+1/2N), utility lead times, generator and UPS capacity, three-phase distribution, busway |
| **Cooling** | Air vs liquid; **facility water** supply temperature and capacity for CDUs; heat rejection capacity; redundancy; ASHRAE ranges |
| **Space** | Rack footprint, height (42–52U), hot/cold aisle layout, clearances for service, white space vs gray space |
| **Structural** | **Floor loading** (NVL72 racks ~1.4 t), slab vs raised floor, overhead support for pipes, busway and cable trays |
| **Access and logistics** | Loading dock, door and corridor sizes, elevators rated for heavy racks, staging and unboxing space |
| **Connectivity** | Fibre entry, cable pathways for thousands of optics, carrier diversity |
| **Environmental** | Temperature, humidity and dew point control; dust and contamination; noise |
| **Fire and safety** | Detection (VESDA), suppression suited to the space, Li-ion battery safety, leak detection for liquid cooling |
| **Physical security** | Access control, CCTV, mantraps, visitor processes |
| **Monitoring** | BMS, EPMS, DCIM, integrated with IT monitoring (DCGM, Mission Control) |
| **Operations** | 24×7 staffing or remote hands, spares, maintenance contracts |
| **Sustainability and compliance** | PUE/WUE targets, renewable power, local codes and permits |

## 🎯 Traps
- "Standard enterprise racks can host GB200 NVL72 with extra fans" is false. NVL72 needs **liquid cooling** and around 120+ kW of power delivery.
- "PUE of 0.9" is impossible. PUE is always ≥ 1.0.
- Lower PUE does not automatically mean less water. Evaporative cooling lowers PUE but **raises WUE**.
- Facility requirements include **floor loading and delivery paths**, not just power and cooling.

## Check yourself
1. What is the approximate maximum power of a DGX H100 system?
   A) 1 kW  B) 3.5 kW  C) 10.2 kW  D) 50 kW
2. A data center has an IT load of 5 MW and a total draw of 6 MW. What is the PUE?
3. Why is liquid cooling required for GB200 NVL72?
4. Name four facility requirements beyond power and cooling.
5. What is one software technique to fit more GPUs within a fixed power budget?

<details><summary>Answers</summary>

1. **C**.
2. 6 / 5 = **1.2**.
3. About 120+ kW per rack is far beyond what air can remove. Water carries about 3,500× more heat per volume, and cold plates take heat directly from the GPUs and CPUs.
4. Any four: floor loading, space and clearances, delivery path (dock, doors, elevator), network connectivity, fire suppression, physical security, environmental control, monitoring, staffing.
5. **GPU power capping** (`nvidia-smi -pl`, DCGM policies, NVIDIA DPS), or higher utilisation through scheduling.
</details>
