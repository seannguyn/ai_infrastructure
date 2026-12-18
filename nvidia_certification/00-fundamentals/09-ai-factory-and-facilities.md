# 09 · The AI Factory & Facilities

> **Used by:** NCA-APC Domain 1 (14%) and context for every APC domain · NCA-AIIO 2.3, 2.4, 2.6
> **Your notes:** [`../../AIDataCenter.md`](../../AIDataCenter.md) (the librarian vs writer analogy and the economics) · [`../../DataCenterPower.md`](../../DataCenterPower.md)

## Learning objectives
- Explain what an **AI factory** is and how it differs from a traditional data center.
- Name the major facility systems: power, cooling, mechanical, controls, monitoring, heat rejection, fire, security and structure.
- Explain why **concentrated AI equipment** raises the stakes for capacity, cooling, coordination, monitoring and availability.
- List the facility requirements for deploying GPU infrastructure.
- Identify common trade and project roles, and match an issue to its owner.
- Distinguish **awareness, competence, authorisation and design authority**.

---

## 1. What is an AI factory?

NVIDIA's definition: a data center purpose-built to **manufacture intelligence at scale**. Data and electricity go in, and **tokens** (predictions, generated content, decisions) come out.

```mermaid
flowchart LR
  E[Electricity] --> F
  D[Data] --> F
  subgraph F["AI factory"]
    T[Training: build models] --> I[Inference: produce tokens]
    I -->|feedback, data flywheel| T
  end
  F --> TOK[Tokens / intelligence<br/>revenue per token]
```

- **Output metric:** tokens per second, tokens per watt, and **cost per token**. Revenue ≈ tokens × price, and the factory's throughput is capped by its **power**. That makes **performance per watt** the key economic driver.
- Your own framing in `AIDataCenter.md` is spot-on: Google search is a *librarian* (index once, cheap lookups). Generative AI is a *writer* that manufactures every answer, so each query costs real compute.

### Traditional data center vs AI factory

| | Traditional / enterprise DC | AI factory |
|---|---|---|
| Workload | Many small, independent apps (web, databases, VMs) | A few huge, tightly coupled jobs (training) + token production (inference) |
| Rack density | 5–15 kW | **40–140 kW today, heading to hundreds of kW** |
| Cooling | Air, raised floor | **Direct liquid cooling** + residual air |
| Rack weight | ~500–1,000 kg | **~1,400 kg+** (NVL72), which affects floor loading |
| Network | North-south, oversubscribed Ethernet | **East-west, non-blocking InfiniBand/Spectrum-X, very many optics** |
| Power profile | Steady, diverse | **Synchronous swings** across MWs |
| Failure impact | One app degrades | One component can stall a job across thousands of GPUs |
| Scale unit | Server or rack | **A rack is "one GPU"** (NVL72). A pod or SU is the build block |
| Build speed | Years | Racing for speed (prefabrication, reference designs, digital twins) |

---

## 2. The major facility systems

```mermaid
flowchart TB
  subgraph Gray["Gray space (support)"]
    P[Power<br/>utility, switchgear, UPS, gens, PDUs]
    M[Mechanical / cooling<br/>CDUs, pumps, chillers, towers, CRAHs]
    HR[Heat rejection<br/>cooling towers, dry coolers]
    FP[Fire protection<br/>detection + suppression]
  end
  subgraph White["White space (IT)"]
    R[GPU racks, network, storage]
  end
  subgraph Ctl["Controls & monitoring"]
    BMS[BMS: mechanical]
    EPMS[EPMS: electrical]
    DCIM[DCIM: assets, capacity, IT + facility]
    SEC[Physical security & access]
  end
  P --> R
  M <--> R
  M --> HR
  Ctl -.monitors.-> P
  Ctl -.monitors.-> M
  Ctl -.monitors.-> R
```

| System | Role | Examples |
|---|---|---|
| **Power** | Deliver reliable, sufficient power | Utility, substations, switchgear, UPS/BESS, generators, PDUs, busway, rPDUs (→ [07](07-electrical-power-fundamentals.md)) |
| **Cooling / mechanical** | Remove heat from IT | CDUs, pumps, piping, valves, CRAHs, in-row coolers, RDHx (→ [08](08-cooling-thermal-fundamentals.md)) |
| **Heat rejection** | Send heat to the atmosphere or reuse it | Chillers, cooling towers, dry coolers, economisers |
| **Controls** | Automate and coordinate equipment | **BMS** (building management), **PLCs** (programmable logic controllers), CDU controllers, sequences of operation |
| **Monitoring** | See status, alarms and trends | **BMS, EPMS, DCIM**, SCADA, leak detection, NVIDIA **Mission Control** / DPS telemetry |
| **Fire protection** | Detect and suppress fire | **VESDA** (very early smoke detection), **pre-action sprinklers**, clean-agent or inert-gas suppression |
| **Physical security** | Control who gets in | Badges, biometrics, mantraps, CCTV, escorted access |
| **Structural & space** | Support the load and organise the site | Floor loading, slab vs raised floor, overhead support structures, **white space** (IT) vs **gray space** (electrical and mechanical) |
| **Connectivity** | Links to the outside world | Fibre entrances, meet-me room, carriers |

### Monitoring systems compared
| System | Focus | Typical users |
|---|---|---|
| **BMS** (Building Management System) | HVAC and mechanical: CDUs, CRAHs, chillers, valves, temperatures, leaks | Facilities and mechanical teams |
| **EPMS** (Electrical Power Monitoring System) | Switchgear, UPS, generators, PDUs, power quality | Electrical / critical facilities |
| **DCIM** (Data Center Infrastructure Management) | Assets, space, power and cooling capacity, rack-level views; bridges IT and facility | Capacity planners, operations |
| **IT monitoring** (DCGM, Prometheus, BCM, Mission Control) | GPUs, nodes, jobs, network | IT / cluster operations |
| **CMMS** (Computerized Maintenance Management System) | Work orders, preventive maintenance schedules, asset history | Maintenance teams |

The AI factory trend is to **integrate** facility and IT telemetry. For example, Mission Control can receive BMS leak alarms and react by draining jobs from affected racks.

---

## 3. Why concentrated AI equipment raises the stakes (APC 1.3)

| Concern | Why density makes it critical |
|---|---|
| **Capacity** | 100+ kW per rack uses up power, cooling and floor capacity fast. Stranded capacity is expensive |
| **Cooling** | Liquid cooling has seconds-to-minutes of thermal buffer, not the minutes of a big air-cooled room. A pump failure becomes a problem very quickly |
| **Coordination** | Electrical, mechanical, controls, network and IT work overlaps in the same small space (busway, pipes and cable trays above the same rack) |
| **Monitoring** | You need fast, integrated visibility to catch issues before GPUs throttle or shut down |
| **Availability** | One rack is now a "single giant GPU" worth millions of dollars, and a job may span hundreds of racks. Downtime is extremely costly |

---

## 4. Facility requirements for GPU infrastructure (AIIO 2.6)

| Requirement | Questions to ask |
|---|---|
| **Power capacity** | How many MW are available now and later? What kW per rack? What redundancy level (N+1, 2N)? Utility lead time? |
| **Power distribution** | Busway or cables? Voltage? Enough breakers and tap-offs? A/B feeds? |
| **Cooling** | Air or liquid? Facility water temperature and capacity? CDUs? Heat rejection capacity? Redundancy? |
| **Floor and structure** | Floor loading (kg/m² or kN/m²), rack weight (~1.4 t for NVL72), slab vs raised floor, overhead support for busway, pipes and cable trays, seismic bracing |
| **Space and access** | Rack footprint and height (42U–52U, OCP/MGX racks), service clearances, **delivery path** (loading dock, door heights, elevator capacity for heavy racks), staging area |
| **Network connectivity** | Fibre paths, cable trays (thousands of optics), carrier diversity, meet-me room |
| **Environmental** | ASHRAE temperature and humidity ranges, contamination (dust, gases), noise |
| **Fire and life safety** | Detection and suppression suited to Li-ion batteries and liquid-cooled gear |
| **Security and compliance** | Physical access control, audit, data sovereignty |
| **Operations** | Staffing (24×7?), spares, remote hands, monitoring integration |
| **Sustainability** | PUE and WUE targets, renewable sourcing, heat reuse |

---

## 5. Roles and ownership (APC 1.4)

| Role | Owns / does | Typical issues they own |
|---|---|---|
| **Electrician / electrical contractor** | Installs and maintains wiring, breakers, busway, rPDUs | Breaker trips, wiring defects, power connections |
| **Electrical engineer (design)** | Electrical design and one-lines | Capacity questions, design changes |
| **Mechanical / HVAC technician** | Cooling equipment, CDUs, CRAHs | Cooling alarms, airflow issues |
| **Pipefitter / plumber** | Piping, valves, manifolds, joints, pressure testing, flushing | Leaks, pipe supports, fittings |
| **Controls / BMS technician** | Sensors, PLCs, BMS points, alarms, sequences | Wrong readings, missing points, alarm configuration |
| **Commissioning agent (CxA)** | Independently verifies systems work as designed | Test procedures, deficiency logs, sign-off |
| **General contractor / construction manager** | Overall construction and coordination | Schedule, trade coordination, site safety on build projects |
| **Project manager** | Scope, schedule, budget, communication | Missing approvals, schedule conflicts |
| **Facility / critical facilities operations** | Runs the site day to day after handover | Alarms, rounds, maintenance, incidents |
| **Data center technician / IT ops** | Racks, servers, cabling, hardware swaps | Server faults, cabling, IT-side alarms |
| **Network engineer** | Switches, fabric, optics | Link down, flapping, configuration |
| **OEM / vendor field service** | Their own equipment (UPS, CDU, DGX) under warranty | Equipment-specific faults and repairs |
| **EHS (Environment, Health & Safety)** | Safety programme, permits, incident investigation | Unsafe conditions, near misses |
| **Security** | Access control, CCTV | Unauthorised access, tailgating |
| **AHJ (Authority Having Jurisdiction)** | Inspector or official who enforces codes | Permits, code compliance inspections |
| **Engineer of Record / design authority** | Approves the design and any changes to it | Any deviation from the design |

🎯 **The exam pattern:** a scenario describes an issue, and you pick **who owns it**. A leaking pipe joint goes to mechanical or pipefitting. A tripped breaker goes to the electrician. A BMS showing the wrong temperature goes to controls. A request to change cooling setpoints beyond the design goes to the design authority or engineer of record via change control.

---

## 6. Awareness vs competence vs authorisation vs design authority (APC 1.5)

This is one of the most important ideas in the APC exam.

| Level | Meaning | Example |
|---|---|---|
| **Awareness** | You *understand and recognise* what something is and why it matters | You know what a CDU does and can read its status screen. **This is what NCA-APC certifies** |
| **Competence (trade qualification)** | You have the training and skills to *perform* the work | A licensed electrician can terminate cables |
| **Authorisation** | You are *permitted by the site* to do a specific task, at a specific time, under a specific permit or procedure | An electrician who is competent still needs the site's permit and LOTO authorisation to work on *this* panel today |
| **Design authority** | You have the *right to decide or change the design* | The engineer of record approves changing the supply temperature or a breaker size |

```mermaid
flowchart LR
  A[Awareness<br/>'I recognise it'] --> C[Competence<br/>'I can do it'] --> AU[Authorisation<br/>'I'm allowed to do it, here, now'] --> DA[Design authority<br/>'I can change how it's designed']
```

> [!IMPORTANT]
> **The NCA-APC credential gives awareness only.** It does not replace trade qualifications, role-specific training or site authorisation. When an exam question tempts you to "just fix it", the answer is almost always: **stop, don't adjust, protect the area if it's safe, document, and escalate to the authorised owner.**

---

## 7. Speeding up AI factory builds
- **Reference designs:** NVIDIA's facility reference designs (e.g. DSX facilities infrastructure, and the SuperPOD data center design guides) standardise power, cooling and controls for NVIDIA platforms.
- **Prefabricated / modular** power and cooling skids, built in a factory and tested before shipping.
- **Digital twins** (Omniverse-based) to design and simulate power, cooling and layout before construction.
- **Integrated commissioning** that tests IT and facility together (→ [APC Domain 4](../nca-apc/04-installation-commissioning.md)).

## Check yourself
1. Give three ways an AI factory differs from a traditional enterprise data center.
2. What is the difference between a BMS and an EPMS?
3. A competent electrician arrives to work on a PDU but has no permit for today. Can they start? Why or why not?
4. Who owns: (a) a BMS point reading 0 °C in a hot aisle; (b) a dripping manifold fitting; (c) a request to raise rack density beyond the design?

<details><summary>Answers</summary>

1. Any three: much higher rack density (40–140 kW), liquid cooling, heavier racks, synchronous power swings, an east-west non-blocking network, a rack acting as one GPU, and higher downtime cost.
2. The BMS monitors and controls mechanical and HVAC systems. The EPMS monitors the electrical distribution (switchgear, UPS, generators, PDUs, power quality).
3. **No.** Competence is not authorisation. They need the site's permit and authorisation (e.g. the LOTO process) for that task.
4. (a) Controls / BMS technician, because the sensor or point mapping is likely wrong. (b) Mechanical / pipefitter, under the leak procedure. (c) The design authority / engineer of record, through change control.
</details>

## References
- NVIDIA glossary, *What is an AI factory?*: https://www.nvidia.com/en-us/glossary/ai-factory/
- NVIDIA DSX facilities infrastructure reference design: https://docs.nvidia.com/dsx/facilities-infra/reference-design-overview
- DGX SuperPOD data center design guide, white space infrastructure: https://docs.nvidia.com/dgx-superpod/design-guides/dgx-superpod-data-center-design-h100/latest/infrastructure.html
