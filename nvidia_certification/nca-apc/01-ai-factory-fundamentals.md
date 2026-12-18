# APC D1 · AI Factory Fundamentals (14%)

> **Deep dive first:** [F09 AI factory & facilities](../00-fundamentals/09-ai-factory-and-facilities.md) · [F03 §5 GB200 NVL72](../00-fundamentals/03-nvidia-hardware-platforms.md#5-rack-scale-gb200-nvl72)
> **Official reading:** NVIDIA glossary *What is an AI factory?* · DSX facilities infrastructure reference design overview · DGX GB rack-scale systems hardware guide

## Objectives (paraphrased from the official blueprint)
1. Recognise the basic purpose of an AI factory and the role of supporting facility infrastructure.
2. Identify the major facility systems: power, cooling, mechanical, controls, monitoring, heat rejection.
3. Explain why concentrated AI equipment raises the importance of capacity, cooling, coordination, monitoring and availability.
4. Identify common trade and project roles, and match an issue to the right owner.
5. Distinguish awareness, trade competence, work authorisation and design authority.

---

## 1 · Purpose of an AI factory
- An AI factory is a data center purpose-built to **turn data and electricity into intelligence (tokens)** through training and inference.
- **The facility is the factory floor.** Without reliable **power in** and **heat out**, the GPUs can't run. A single GB200 NVL72 rack draws about 120–132 kW and must reject the same amount of heat continuously.
- Facility infrastructure exists to keep the IT equipment within its **required operating conditions** (voltage, temperature, flow, humidity) **all the time**.

## 2 · Major facility systems
| System | One-line purpose | Example equipment |
|---|---|---|
| **Power** | Deliver reliable, sufficient electricity | Switchgear, transformers, UPS/BESS, generators, PDUs, busway, rack PDUs, power shelves |
| **Cooling** | Remove heat from the IT equipment | CDUs, cold plates, CRAHs, in-row coolers, RDHx |
| **Mechanical** | Move fluids and air | Pumps, piping, valves, manifolds, fans, heat exchangers |
| **Controls** | Automatically operate equipment to setpoints and sequences | BMS, PLCs, CDU controllers, VFDs |
| **Monitoring** | Show status, alarms and trends | BMS, EPMS, DCIM, leak detection, Mission Control/DPS dashboards |
| **Heat rejection** | Move heat out of the building | Chillers, cooling towers, dry coolers, adiabatic coolers |

Supporting systems include fire detection and suppression, physical security, structure (floor loading) and network connectivity.

## 3 · Why concentration raises the stakes
| Factor | Traditional DC | AI factory | Consequence |
|---|---|---|---|
| Rack power | 5–15 kW | 40–140 kW | **Capacity** runs out faster; circuits and busway are larger |
| Cooling | Air, minutes of thermal buffer | Liquid, **seconds to minutes** of buffer | Cooling faults become critical quickly |
| Space | Room for each trade | Electrical, mechanical, controls and network all in the same tight space | **Coordination** between trades is essential |
| Value per rack | Thousands of dollars | **Millions** of dollars; a rack behaves like one giant GPU | **Availability** and fast response matter |
| Interdependence | Loose | Tight: power ↔ cooling ↔ controls ↔ compute | **Monitoring** must be integrated and visible |
| Weight | ~0.5–1 t | ~1.4 t+ | Floor loading, lifting, delivery path |

## 4 · Roles: match the issue to the owner
| Issue | Owner |
|---|---|
| Tripped breaker, loose termination, damaged power cable | **Electrician / electrical contractor** (authorised) |
| Leak at a manifold fitting, pipe support failure | **Pipefitter / mechanical contractor** |
| CDU pump alarm, CRAH failure | **Mechanical / HVAC technician** (or the OEM service for the CDU) |
| Sensor reading obviously wrong; alarm not reaching the BMS | **Controls / BMS technician** |
| Test procedure, deficiency list, sign-off | **Commissioning agent (CxA)** |
| Schedule clash between trades, missing approval | **Project manager / general contractor** |
| Request to change setpoints or capacity beyond the design | **Design authority / engineer of record**, through change control |
| Server fault, cabling to a GPU tray | **Data center technician / IT ops** |
| Unsafe condition, near miss, injury | **EHS / site safety**, plus your supervisor |
| Unknown person in the data hall | **Security** |
| Code compliance, permits, inspection | **AHJ** (via the project team) |

## 5 · Awareness vs competence vs authorisation vs design authority
| Level | Question it answers | Who |
|---|---|---|
| **Awareness** | "Do I recognise what this is and why it matters?" | Anyone holding NCA-APC |
| **Trade competence** | "Am I trained and qualified to do this work?" | A licensed electrician, certified pipefitter |
| **Work authorisation** | "Am I permitted to do *this* task, *here*, *now*, under *this* permit or procedure?" | Granted by the site (permits, LOTO, MOP approval) |
| **Design authority** | "Can I change how the system is designed?" | Engineer of record, design team |

**The golden rule:** awareness lets you *recognise and report*. Competence plus authorisation lets someone *act*. Only the design authority can *change the design*.

---

## Scenario practice

**S1.** You notice a CDU display reading outside its labelled range. You know what a CDU is but are not a mechanical technician.
→ *Record the reading, time and location, and escalate to the authorised mechanical owner per the site procedure. Do not adjust setpoints.*

**S2.** An electrician says they can quickly resize a breaker to fit an extra rack.
→ *Breaker sizing is a design decision. It needs the design authority and change control, plus a permit and authorisation for the work.*

**S3.** Why does a 130 kW liquid-cooled rack make a pump failure more urgent than a CRAH failure in a legacy 5 kW-per-rack room?
→ *Concentrated heat plus a small thermal buffer means temperatures rise within seconds to minutes. Legacy rooms have more air mass and lower density.*

## 🎯 Traps
- "I'm APC certified, so I can perform the repair": **no**. It's awareness only.
- A *competent* worker without *authorisation* still can't start.
- Escalate to the **owner of that system**, not just "IT", "the manager" or "whoever is nearby".

## Check yourself
1. Name the six major facility systems from the blueprint.
2. Give three reasons dense AI racks raise operational stakes.
3. What is the difference between work authorisation and design authority?
4. Who owns: a BMS point showing the wrong rack inlet temperature?

<details><summary>Answers</summary>

1. Power, cooling, mechanical, controls, monitoring, heat rejection.
2. Any three: capacity runs out faster, less thermal buffer, more trades in the same space, higher value and impact per rack, tight interdependence, weight.
3. Work authorisation permits a specific person to do a specific task at a specific time under a permit or procedure. Design authority is the right to approve or change the system's design.
4. **Controls / BMS technician**: sensor, point mapping or calibration.
</details>
