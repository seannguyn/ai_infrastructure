# 07 · Electrical Power Fundamentals

> **Used by:** NCA-APC Domain 2 (18%) and parts of 4–6 · NCA-AIIO 2.3, 2.6 · NCP-AII (site readiness)
> **Your notes:** [`../../DataCenterPower.md`](../../DataCenterPower.md) (the chip→facility ladder and cluster math are a great companion to this file)
> **Labs:** 🧪 [Lab 09 – Power & thermal telemetry](../labs/lab-09-power-thermal-telemetry.md) · 🧪 [Lab 10 – Facility tabletop](../labs/lab-10-facility-tabletop-exercises.md)

## Learning objectives
- Use V, A, W, VA, Wh and power factor correctly, and do single-phase and three-phase power math.
- Trace the power path from utility to GPU and name the purpose of each component.
- Explain UPS modes, generators, ATS/STS, BESS and how backup power works over time.
- Explain redundancy (N, N+1, 2N, distributed redundant), A/B feeds and why they constrain usable capacity.
- Read a simple one-line diagram and rack PDU label, and know which alarms to escalate.

> [!IMPORTANT]
> The NCA-APC exam tests **awareness, reading supplied information and escalation**, not design calculations. The math here is for **deep understanding** and the pro track. On the APC exam, recognise components and pick the safe, correct escalation.

---

## 1. Units and the core formulas

| Quantity | Symbol | Unit | Analogy (water in a pipe) |
|---|---|---|---|
| Voltage | V | volt (V) | Pressure |
| Current | I | ampere (A) | Flow rate |
| Resistance | R | ohm (Ω) | Pipe narrowness |
| Power (real) | P | watt (W, kW, MW) | Work done per second |
| Apparent power | S | volt-ampere (VA, kVA) | What the wires and transformers must carry |
| Energy | E | watt-hour (Wh, kWh, MWh) | Total water delivered over time, which is what you get billed for |

- **Ohm's law:** V = I × R. **DC power:** P = V × I.
- **AC power factor (PF):** P (kW) = S (kVA) × PF. Modern server PSUs have PF ≈ 0.95–0.99. UPS and generators are rated in **both kVA and kW**, so check both.
- **Single-phase AC:** P = V × I × PF.
- **Three-phase AC:** P = **√3 × V(line-to-line) × I × PF** (√3 ≈ 1.732). Three-phase delivers more power per conductor, so it is standard for racks and facilities.
- **Energy:** E = P × t. A 10 kW rack running 24 hours uses 240 kWh.

### Regional voltages (low voltage)
| Region | Single-phase | Three-phase (line-to-line) | Frequency |
|---|---|---|---|
| North America | 120 V / 208 V / 277 V | **208 V, 415 V, 480 V** | 60 Hz |
| Europe / Australia / most of Asia | **230 V** | **400 V (415 V)** | 50 Hz |

### Worked examples
1. **DGX H100 (10.2 kW) on 415 V three-phase, PF 0.95:**
   I = 10,200 / (1.732 × 415 × 0.95) ≈ **15 A per phase**.
2. **A 40 kW AI rack on 415 V three-phase:** I ≈ 40,000 / 683 ≈ **59 A per phase**.
   A 63 A breaker derated to 80% for continuous load gives only ~50 A, so one 63 A feed is **not** enough. You need bigger feeds or more circuits.
3. **A GB200 NVL72 at about 132 kW:** I ≈ 132,000 / 683 ≈ **193 A per phase**. This is why these racks use several power shelves, heavy whips or busway, and DC busbars inside the rack.

> [!TIP]
> **Continuous-load derating:** in the US (NEC), a circuit should carry at most **80%** of its breaker rating for continuous loads. Other jurisdictions have equivalents. For the exam, remember that **nameplate breaker size is not the usable capacity.**

---

## 2. The power path: grid to GPU

```mermaid
flowchart TB
  U["Utility grid<br/>HV/MV, e.g. 11–132 kV"] --> SS["Substation / MV switchgear"]
  SS --> TX["Transformer: MV → LV (400/415/480 V)"]
  G["Standby generator(s)<br/>diesel/gas, starts in ~10–15 s"] --> ATS
  TX --> ATS["ATS: Automatic Transfer Switch<br/>chooses utility or generator"]
  ATS --> SWB["LV switchgear / main switchboard"]
  SWB --> UPS["UPS (double conversion)<br/>+ batteries / BESS: rides through the gap"]
  UPS --> PDU["PDU / RPP: breakers, metering<br/>(may include a transformer)"]
  PDU --> BW["Busway (overhead) or cables/whips"]
  BW --> RPDU["Rack PDU (rPDU) or in-rack power shelf"]
  RPDU --> PSU["Server PSU: AC → DC (12 V or 48–54 V)"]
  PSU --> VRM["VRM next to the GPU: 48 V → ~1 V, hundreds of amps"]
  VRM --> GPU["GPU / CPU silicon"]
```

| Component | Purpose | What you might see or read | Typical alarms |
|---|---|---|---|
| **Utility service / substation** | Brings grid power in at high or medium voltage | Utility meter, MV switchgear | Utility failure, voltage sag |
| **MV/LV transformer** | Steps voltage down | Nameplate kVA, temperature gauge | Over-temperature |
| **Switchgear / switchboard** | Large breakers that distribute and protect circuits | Breaker positions (open/closed/tripped), one-line labels | Breaker trip, ground fault |
| **Generator** | Long-duration backup power | Status (auto/off/run), fuel level, coolant temperature, run hours | Fail to start, low fuel, high temperature |
| **ATS** | Automatically switches the load to the generator when utility fails, and back when it returns | Source indicator (normal/emergency) | Transfer failure |
| **UPS** | Provides clean power and **bridges the seconds** before the generator takes load. Filters disturbances | Mode (online/battery/bypass), load %, battery runtime | **On battery**, **on bypass**, overload, battery fault |
| **Batteries / BESS** | Energy store for the UPS (VRLA lead-acid or Li-ion). BESS is larger and can also do grid services | Battery string status, temperature, state of charge | Battery string failure, thermal alarm |
| **STS (static transfer switch)** | Fast electronic switch between two sources (A/B) for single-corded loads | Active source | Transfer events |
| **PDU / RPP** | Floor-level distribution to racks, with branch breakers and metering | Breaker panel labels, kW per circuit | Overload, breaker trip |
| **Busway** | Overhead busbar with plug-in **tap-off boxes**. Flexible and suited to high density | Tap-off labels, breaker sizes | Over-temperature at joints |
| **Rack PDU (rPDU)** | Distributes power to servers in the rack. Types: basic, metered, monitored (per-outlet), switched (remote on/off per outlet) | Inlet/outlet current display, A/B labelling | High current, outlet trip |
| **Power shelf + busbar (OCP/MGX/NVL72)** | Converts AC to **48–54 V DC** in the rack and feeds a vertical busbar. May include battery backup units (BBUs) | Shelf status LEDs | PSU fault, shelf alarm |
| **Server PSU** | AC → DC. Usually **redundant** (N+1 or N+N) | PSU LEDs | PSU failure (degraded redundancy) |
| **VRM** | Final conversion right at the chip | (on-board) | — |

**Each conversion loses a few percent of energy as heat.** That is why designs move toward fewer conversions, higher distribution voltages, and DC distribution. NVIDIA has published an **800 V DC** power architecture for future megawatt-class racks.

---

## 3. Backup power in time order

```mermaid
sequenceDiagram
  participant Grid
  participant UPS
  participant Gen as Generator
  participant Load as IT load
  Grid->>Load: Normal: utility → UPS (online) → load
  Note over Grid: t=0 Utility fails
  UPS->>Load: Batteries carry the load instantly (0 ms interruption)
  Gen->>Gen: t≈1–10 s: start and stabilise
  Gen->>Load: t≈10–15 s: ATS transfers to generator; UPS recharges batteries
  Note over Gen: runs for hours to days on stored fuel (often 24–72 h)
  Grid->>Load: Utility returns → ATS retransfers after stability delay
```

### UPS types and modes
| Type | How | Use |
|---|---|---|
| **Online double-conversion** | AC → DC → AC all the time. The batteries are always "in line" | **Standard in data centers**: zero transfer time, cleanest power |
| Line-interactive | Regulates voltage and switches to battery on failure (a few ms) | Small rooms, offices |
| Standby/offline | Switches to battery on failure | Desktops |

| UPS mode | Meaning | Risk |
|---|---|---|
| **Online / normal** | The inverter feeds the load and batteries are charged | — |
| **On battery** | Input power has been lost and the batteries are discharging | **Limited runtime (minutes): escalate immediately** |
| **Static bypass** | The UPS electronics are bypassed automatically (fault or overload) and the load sits on raw utility power | **No battery protection.** A utility blip now drops the load |
| **Maintenance bypass** | A manual bypass so the UPS can be serviced | Planned only, under a MOP |
| **Eco-mode** | Runs on bypass for efficiency and switches to the inverter on a disturbance | A trade-off of efficiency against protection |

---

## 4. Redundancy

| Level | Meaning | Example | Tolerates |
|---|---|---|---|
| **N** | Exactly enough capacity for the load | 4 UPS modules for 4 modules' worth of load | No failures |
| **N+1** | One spare component | 5 modules for a 4-module load | One component failure |
| **N+2** | Two spares | 6 modules for 4 | Two failures, or one failure during maintenance |
| **2N** | Two completely independent systems (A and B), each able to carry 100% | A-side UPS + B-side UPS | Loss of an entire side (path redundancy) |
| **2N+1** | 2N with a spare on each side | — | A side lost plus a component failure |
| **Distributed redundant (e.g. 4N/3, "catcher")** | Load spread over several systems so that losing any one leaves enough capacity | 4 systems, each loaded to 75% | One system lost, with better utilisation than 2N |

**A/B (dual-path) power:** most IT gear has **two or more PSUs** fed from **A and B** sources.
- In a **2N** design, **each feed must carry the whole load alone** if the other fails. **Keep each side ≤ 50% of its capacity** during normal operation, or a single-side failure overloads the survivor and causes a **cascade failure**.
- Plugging both PSUs into the **same** feed, or into the same rPDU, quietly removes redundancy. This is a classic installation defect.

**Concurrent maintainability:** any component can be taken out for planned maintenance without dropping the load.
**Fault tolerance:** any *unplanned* single failure does not drop the load.
**Single point of failure (SPOF):** one component whose failure drops the load, e.g. a single ATS feeding everything.

### Uptime Institute tiers (reference)
| Tier | Description | Availability (design) |
|---|---|---|
| I | Basic capacity, N, no redundancy | 99.671% |
| II | Redundant capacity components (N+1) | 99.741% |
| III | **Concurrently maintainable**: multiple paths, one active | 99.982% |
| IV | **Fault tolerant**: 2N, multiple active paths, compartmentalised | 99.995% |

AI training clusters sometimes use **less** redundancy for GPU racks than enterprise sites (for example N+1 UPS, or no UPS for some loads). The reasoning is that checkpoints make a power loss recoverable and the redundancy cost is huge at MW scale. Inference, storage and network gear usually stay fully protected. This is a design decision for the design authority, not a technician.

---

## 5. Density, capacity and AI-specific challenges

| Topic | What to know |
|---|---|
| **Rack density** | Legacy racks run 5–15 kW. A DGX H100 rack runs ~40 kW. **GB200/GB300 NVL72 runs ~120–140 kW**. Future racks are planned at hundreds of kW to 1 MW |
| **Nameplate vs actual vs peak** | Nameplate is the PSU's maximum. Actual is measured draw. Peak includes **transients**. Plan for peak, and measure actual |
| **Power swings** | Synchronous training makes thousands of GPUs ramp up and down together (compute ↔ communicate phases). That creates **large, fast load swings** that stress UPS systems, generators and even the grid. Mitigations include power smoothing, energy storage, and GPU power capping or ramp control |
| **Stranded capacity** | Power that is provisioned but can't be used, because cooling, space or breakers run out first, or because of 2N reservation. Coordinate power with cooling |
| **Routing and space** | High-density racks need larger cables or busway, more tap-offs, heavier supports, and coordination with liquid-cooling pipework overhead or under the floor |
| **Power capping** | Software limits on GPU or server power (e.g. `nvidia-smi -pl`, DCGM policies, NVIDIA DPS) to fit within a power budget. It trades a few percent of performance for density |
| **Grid constraints** | Utility interconnection lead times are often **years**. Power availability is now the main constraint on where AI factories are built |

### Power quality
Voltage sags and swells, transients, **harmonics** (distortion from non-linear loads such as PSUs and VFDs), frequency deviation and poor power factor. UPS units and power conditioning protect IT loads. EPMS power-quality meters record events.

---

## 6. Monitoring the electrical system

- **EPMS (Electrical Power Monitoring System):** real-time metering, waveform capture, alarms and trends for switchgear, UPS units, generators, PDUs and branch circuits.
- **BMS (Building Management System):** mainly mechanical, but often integrates key electrical status.
- **DCIM:** asset, capacity and power-chain views across IT and facility (→ [09](09-ai-factory-and-facilities.md)).
- **NVIDIA DPS (Dynamic Power Software)** and **Mission Control** link the facility power chain (shown as one-line/PDN diagrams) to GPU power management and capping.

| Common electrical alarm | What it means | Correct awareness-level response |
|---|---|---|
| UPS on battery | Utility or input power lost | Notify the on-call electrical/critical facilities lead **immediately**. Runtime is limited |
| UPS on bypass | The load has no battery protection | Report and escalate. Do not attempt a reset yourself |
| Breaker tripped | Overcurrent or fault | **Do not reset.** Report location and circuit ID to the authorised electrician |
| rPDU high current / overload warning | Approaching breaker limit | Report. Don't add load. Verify A/B balance with the owner |
| Generator fail-to-start / low fuel | Backup is at risk | Escalate to facilities |
| Ground fault | Current leaking to ground | Escalate. Keep clear |
| Burning smell, buzzing, discolouration, damaged cable | Possible fault or arc risk | **Stop, keep clear, protect the area, escalate.** Follow the site emergency procedure |

---

## 7. Reading a simplified one-line diagram

```mermaid
flowchart TB
  UA[Utility A] --> TA[TX-A] --> ATSA[ATS-A]
  GA[GEN-A] --> ATSA --> UPSA[UPS-A] --> PDUA[PDU-A]
  UB[Utility B] --> TB[TX-B] --> ATSB[ATS-B]
  GB[GEN-B] --> ATSB --> UPSB[UPS-B] --> PDUB[PDU-B]
  PDUA -->|A feed| R1[Rack 01: PSU1, PSU3]
  PDUB -->|B feed| R1b[Rack 01: PSU2, PSU4]
```

How to read it:
- Lines show **power flow**, normally top (source) to bottom (load).
- Look for **independent A and B paths**: this is a 2N design.
- Identify **sources** (utility, generator), **transfer** points (ATS), **conditioning and backup** (UPS), **distribution** (PDU) and **loads** (racks).
- Check every label: equipment ID, rating (kVA/A) and the normal open or closed position of breakers.
- Practise in 🧪 [Lab 10, Exercise 1](../labs/lab-10-facility-tabletop-exercises.md).

---

## Check yourself
1. The UPS panel shows "Static Bypass". What does that mean for the IT load?
2. Why must each side of a 2N A/B system stay at or below 50% load?
3. Put these in order from grid to chip: PDU, VRM, ATS, UPS, transformer, PSU, rPDU.
4. Why might an AI training hall's power draw swing by megawatts within seconds?
5. You find a tripped breaker on an rPDU feeding a GPU server. What do you do?

<details><summary>Answers</summary>

1. The load is running on raw utility power with **no battery protection**. A utility disturbance would drop it, so escalate.
2. If one side fails, the other must carry 100% of the load. Above 50% each, the surviving side overloads and the failure cascades.
3. Transformer → ATS → UPS → PDU → rPDU → PSU → VRM.
4. Thousands of GPUs alternate together between compute-heavy and communication phases, or start and stop together, so power ramps synchronously.
5. **Do not reset it.** Note the location, rack, rPDU, outlet or circuit ID and time. Report it to the authorised electrical owner or on-call engineer, and follow the site procedure.
</details>

## References
- NVIDIA DGX SuperPOD data center design, electrical: https://docs.nvidia.com/dgx-superpod/design-guides/dgx-superpod-data-center-design-h100/latest/electrical.html
- NVIDIA DPS, one-line diagrams and PDN topology: https://docs.nvidia.com/datacenter/dps/versions/latest/sdk/administrator/operations/pdn_diagrams.html
- NVIDIA DSX facilities infrastructure reference design: https://docs.nvidia.com/dsx/facilities-infra/reference-design-overview
- Uptime Institute tier classification: https://uptimeinstitute.com/tiers
