# APC D2 · Power Infrastructure Awareness (18%)

> **Deep dive first:** [F07 Electrical power fundamentals](../00-fundamentals/07-electrical-power-fundamentals.md)
> **Labs:** 🧪 [Lab 10 Ex 1 – Read a one-line](../labs/lab-10-facility-tabletop-exercises.md) · 🧪 [Lab 09 – GPU power telemetry](../labs/lab-09-power-thermal-telemetry.md)
> **Official reading:** NVIDIA DPS *One-Line Diagrams and PDN Topology* · DGX SuperPOD *Electrical Specifications* · DPS sample dashboards · DSX facilities reference design

## Objectives (paraphrased)
1. Identify power-path components (source, switchgear, backup generation, UPS/BESS, distribution, PDU or busway, rack connection) in a diagram or scenario.
2. Explain the basic purpose of backup power, redundancy, separation and monitoring, **without calculating or selecting a design**.
3. Recognise how dense equipment affects capacity, routing, space, access, support and coordination with cooling.
4. Read basic supplied electrical information: labels, simplified one-lines, status indications, capacity statements, operating limits.
5. Recognise electrical warnings, alarms, abnormal status, damage or scope boundaries, and choose the correct escalation.

---

## 1 · The power path, component by component

```mermaid
flowchart LR
  SRC["Source<br/>utility / on-site"] --> SWG["Switchgear<br/>protect + distribute"]
  GEN["Backup generation<br/>generators"] --> ATS["Transfer<br/>ATS"]
  SWG --> ATS --> UPS["UPS / BESS<br/>ride-through + clean power"]
  UPS --> DIST["Distribution<br/>PDU / RPP / busway"]
  DIST --> RACK["Rack connection<br/>rPDU / power shelf / busbar"]
  RACK --> IT["IT equipment PSUs"]
```

| Component | Recognise it by | Purpose (one line) |
|---|---|---|
| **Source (utility)** | Incoming service, utility meter, MV equipment | Primary power from the grid |
| **Switchgear** | Large cabinets with big breakers, often in electrical rooms | Protects circuits and routes power |
| **Transformer** | kVA nameplate, humming, often outdoors or in its own room | Changes voltage (MV → LV) |
| **Generator** | Engine and alternator, fuel tank, exhaust | Long-duration backup when utility fails |
| **ATS** | Panel showing "Normal / Emergency" source | Automatically switches between utility and generator |
| **UPS** | Cabinets with display: Online / On battery / Bypass | Bridges the gap until the generator runs; conditions power |
| **Batteries / BESS** | Battery cabinets or racks; Li-ion or VRLA | Stored energy for the UPS, or larger-scale storage |
| **PDU / RPP** | Floor cabinets with breaker panels and labels | Distributes power to rows and racks |
| **Busway** | Overhead metal duct with **tap-off boxes** | Flexible high-capacity distribution to racks |
| **Rack PDU (rPDU)** | Vertical strip in the rack with outlets and a display | Final distribution to servers; often metered |
| **Power shelf / busbar** | 1U shelves in the rack + vertical copper busbar (NVL72/MGX) | Converts to DC (~48–54 V) and feeds trays |

## 2 · Backup, redundancy, separation, monitoring (concepts only)
| Concept | Purpose | Look for |
|---|---|---|
| **Backup power** | Keep the load running through utility failures | UPS (seconds to minutes) + generators (hours to days) |
| **Redundancy** | Survive a component failure or maintenance without dropping the load | Labels like **N+1**, **2N**; spare UPS modules, pumps, PSUs |
| **Separation** | Independent paths so one failure (or fire, or maintenance) can't take out both | **A and B feeds**, colour-coded or labelled; separate rooms and routes |
| **Monitoring** | See status and alarms early | EPMS, BMS, DCIM, rPDU displays, DPS dashboards |

> [!NOTE]
> The exam says *without calculating or selecting a design*. Know **why** 2N exists, not how to size it. Know that **both PSUs of a dual-corded server should be on different feeds (A and B)**, and that **each feed must be able to carry the whole load**.

## 3 · How density changes the electrical picture
| Aspect | Effect of 40–140 kW racks |
|---|---|
| **Capacity** | Far more power per rack, so floor PDUs, busway and breakers fill quickly. Stranded capacity appears if cooling or space runs out first |
| **Routing** | Larger conductors, more circuits per rack, overhead busway. Paths must not clash with liquid-cooling pipes or cable trays |
| **Space** | Bigger electrical rooms, power shelves inside racks, clearances in front of panels |
| **Access** | Working clearances in front of electrical equipment must stay clear; heavy racks restrict movement |
| **Support** | Overhead busway and cables need structural support coordinated with other trades |
| **Coordination with cooling** | Every kW of power is a kW of heat. Power upgrades without cooling upgrades fail. Electrical and leak risks overlap near liquid |

## 4 · Reading supplied electrical information

### Labels
A typical rack PDU or circuit label carries:
```
PDU-2A / Panel RPP-2A-03 / Circuit 14-16-18
3Ø 415V 32A  — Feeds: Rack C07 (A-side)
```
Read it as: source **PDU-2A**, panel **RPP-2A-03**, **three-phase 415 V** circuit, breaker **32 A**, poles 14/16/18, feeding the **A side** of rack C07. Its partner should be a **B-side** circuit from a different PDU.

### Status indications
| Indication | Meaning |
|---|---|
| UPS **Online / Normal** | Healthy: inverter feeding the load, batteries charged |
| UPS **On Battery** | Input lost; limited runtime. **Escalate now** |
| UPS **Bypass** | No battery protection. Escalate |
| ATS on **Emergency** source | Running on generator |
| Breaker handle in the **mid / tripped** position | Fault or overload. **Do not reset**; report |
| rPDU current near or above the warning threshold | Close to the limit. Report; don't add load |
| PSU LED amber/red | PSU failed; redundancy is degraded |

### Capacity statements and limits
- "Rated 400 A, max continuous 320 A" shows the **derating** for continuous load. Use the stated *operating* limit, not the nameplate.
- "Each feed sized for 100% of rack load (2N)" means a single feed above 50% in normal operation is a concern.
- On the exam, **compare the supplied reading with the supplied limit**. If it's outside the limit, or trending toward it abnormally, escalate.

### Simplified one-lines
- Read **top to bottom** (source → load). Identify sources, transfer points, UPS, distribution and loads.
- **Normally open (NO)** vs **normally closed (NC)** breakers show how paths are arranged (e.g. a tie breaker is normally open).
- Practise in 🧪 [Lab 10 Ex 1](../labs/lab-10-facility-tabletop-exercises.md).

## 5 · Warnings, alarms, damage, scope boundaries: what to do
| Situation | Correct response |
|---|---|
| UPS on battery alarm | Notify the electrical / critical facilities on-call **immediately**, with location, UPS ID and time. Follow the EOP |
| Breaker tripped | **Do not reset.** Record the location and circuit ID, and report to the authorised electrician. Resetting can re-energise a fault |
| Burning smell, smoke, arcing sound, scorch marks | **Stop. Keep clear. Warn others. Follow the emergency procedure** (alarm, evacuate if required) and escalate |
| Damaged cable insulation, crushed whip, exposed conductor | Don't touch. Barricade if it's safe. Report to the electrical owner |
| Open panel, missing cover, exposed live parts | Keep clear. Report. Don't close it or "make it safe" yourself unless authorised |
| A task requires opening electrical enclosures and you aren't authorised | **Outside your scope.** Stop and contact the authorised person |
| Both PSUs of a server plugged into the same feed | Report the redundancy defect to the owner. Don't re-cable live gear unless authorised |
| Warning labels (arc flash, high voltage) | Respect the boundaries. Enter only if qualified, authorised and wearing the required PPE |

## 🎯 Traps
- "Reset the breaker to restore service quickly": **wrong**. Escalate.
- "Plug the new server into whichever outlet has space": wrong. It must follow the A/B labelling and capacity plan.
- "The UPS is on bypass but everything is running, so it's fine": wrong. Protection is lost.
- Nameplate rating is **not** usable capacity. Use the supplied limit.

## Check yourself
1. In order: UPS, generator, rPDU, switchgear, busway, ATS. Which provides ride-through for the seconds before the generator starts?
2. A label reads "Feeds Rack D04 B-side". What should the other PSU of each dual-corded server in D04 connect to?
3. An rPDU display shows 29 A on a circuit labelled "max continuous 25.6 A". What do you do?
4. Why does density affect electrical routing?

<details><summary>Answers</summary>

1. The **UPS** (with its batteries or BESS).
2. The **A-side** feed, from a separate source path.
3. It's above the stated operating limit. **Report and escalate immediately** to the electrical owner, add no load, and follow the procedure.
4. Higher power needs larger conductors and more circuits or busway, with supports and clearances, all competing for the same overhead or underfloor space as cooling pipework and cable trays. That makes cross-trade coordination essential.
</details>
