# APC D5 · Operations & Maintenance Awareness (15%)

> **Deep dive first:** [F11 Operations & monitoring](../00-fundamentals/11-operations-and-monitoring.md)
> **Labs:** 🧪 [Lab 10 Ex 3 (alarm triage), Ex 5 (handoff/incident), Ex 6 (write a MOP)](../labs/lab-10-facility-tabletop-exercises.md) · 🧪 [Lab 04 – dashboards in practice](../labs/lab-04-gpu-monitoring-dcgm.md)
> **Official reading:** ASHRAE AI DC Framework *Operations and Maintenance* and *Energy and Thermal Efficiency* · Mission Control *Observability* · DPS sample dashboards · NIST SP 800-53 Rev. 5

## Objectives (paraphrased)
1. Identify the purpose of dashboards, alarms, trends, logs, rounds and status indicators.
2. Compare a supplied reading or status with a stated range, limit, baseline or procedure, and recognise when to escalate.
3. Explain why maintenance, isolation, shutdown, restart and configuration changes need planning, authorisation, stakeholder communication and rollback preparedness.
4. Describe the role of SOPs and MOPs in safe, controlled execution.
5. Describe interdependencies among power, cooling, mechanical, controls and compute, and recognise common cross-system symptoms (without detailed troubleshooting).
6. Identify the information needed for an incident report, work record, shift handoff or escalation.
7. Describe how operational decisions affect energy and water efficiency, and recognise chances to improve utilisation while keeping required conditions.
8. Describe the role of preventive maintenance in recognising equipment conditions, trends and requirements that affect reliability.

---

## 1 · The operator's toolkit
| Tool | Purpose | Example |
|---|---|---|
| **Dashboard** | At-a-glance live status of many systems | DCIM floor view; DPS power dashboard; Grafana GPU view |
| **Alarm** | Notifies that a condition needs attention, with a priority | "CDU-C2 LOW FLOW – CRITICAL" |
| **Trend** | A value over time, which reveals slow drift before an alarm | Filter ΔP rising for 2 weeks |
| **Log** | A timestamped record of events and actions | BMS alarm log, UPS event log, shift log |
| **Rounds** | Scheduled physical walk-throughs to **see, hear and smell** what sensors miss | Spotting a drip, a noisy pump bearing, a blocked tile, an open containment door |
| **Status indicator** | Local LEDs and displays on equipment | PSU LED amber, UPS mode screen, valve position indicator |

## 2 · Comparing readings: limit, range, baseline, procedure

```mermaid
flowchart TD
  R[Reading] --> L{Outside supplied<br/>limit / range?}
  L -->|Yes| ESC[Escalate per procedure<br/>priority by severity]
  L -->|No| B{Different from<br/>normal baseline<br/>or trending badly?}
  B -->|Yes| REP[Report / raise work request<br/>note trend, keep watching]
  B -->|No| OK[Normal: log on rounds sheet]
```

| Reading | Limit / baseline | Verdict |
|---|---|---|
| Rack inlet 26 °C | Range 18–27 °C | Within range: normal, but near the top, so watch it |
| Rack inlet 29 °C | Range 18–27 °C | **Outside range: escalate** |
| Pump motor current 18 A | Alarm at 20 A; usual 12 A | Below the alarm but **50% above baseline: report** |
| UPS load 46% per side (2N) | Keep each side ≤ 50% | Normal but close; note it for capacity planning |
| UPS load 58% on side A (2N) | ≤ 50% | **Abnormal: redundancy at risk. Escalate** |
| Leak sensor "NORMAL" but you see drips | — | **Trust your eyes. Escalate** (the sensor may be faulty or misplaced) |

## 3 · Planned work: why planning, authorisation, communication and rollback matter
Maintenance, **isolation** (taking equipment out of service), **shutdown**, **restart** and **configuration changes** are where most self-inflicted outages happen.

| Element | Why |
|---|---|
| **Planning** | Identify what is affected upstream and downstream (e.g. isolating CDU-C2 removes cooling from 4 racks) |
| **Authorisation** | The right people approve: change board, facility manager, design authority where relevant. Permits are issued |
| **Stakeholder communication** | IT/compute may need to **drain jobs**; security, NOC and customers may need notice; other trades must know |
| **Rollback preparedness** | If the change fails, you can return to the previous safe state quickly (steps, parts and people ready) |
| **Verification** | Confirm the system is back to normal afterwards (readings, alarms cleared, redundancy restored) |

## 4 · SOPs and MOPs (and EOPs)
| | **SOP** | **MOP** | **EOP** |
|---|---|---|---|
| For | Routine, repeated tasks | A specific, planned change or maintenance event | Emergencies and failures |
| Example | Daily rounds; weekly generator visual check | Replace a CDU pump; transfer the UPS to maintenance bypass | Utility failure; leak; CRAH loss |
| Content | Standard steps | Scope, risk, prerequisites, approvals, **step-by-step actions with checkpoints**, verification, **rollback (back-out) plan**, contacts | Immediate actions, safety, escalation tree |
| Purpose | Consistency | **Controlled, safe execution of non-routine work** | Fast, correct response under stress |

A good MOP is **specific** (equipment IDs), **sequenced**, has **hold points** (stop and verify before continuing), and includes **rollback**. Follow it **exactly**. If reality differs from the MOP, **stop** and escalate. Don't improvise.

## 5 · Interdependencies and cross-system symptoms
| What you observe | Could originate in |
|---|---|
| GPU nodes throttling or shutting down across a row | **Cooling** (CDU flow, supply temperature) or **power** (capping) |
| CDU alarm right after a power event | **Power**: a pump lost power or restarted |
| Hot spots after rack moves | **Airflow**: missing blanking panels, containment gaps |
| BMS shows everything normal but IT reports hot GPUs | **Controls/monitoring**: a sensor fault or wrong point mapping |
| Power draw drops suddenly on several racks | **Compute**: jobs crashed or drained, or an upstream breaker trip |
| Pumps hunting (speeding up and slowing down) | **Controls** tuning, or rapidly changing IT load |

**The awareness-level task** is to **recognise that the symptom might come from another system, and inform both owners** (facility and IT). It isn't to troubleshoot in depth.

## 6 · What goes into records and escalations
| Record | Must include |
|---|---|
| **Escalation / incident report** | **System, location, condition observed, time, current status, immediate concern / impact**, actions taken, who has been notified |
| **Work record (work order)** | Asset ID, work performed, parts used, readings before and after, who did it, when, follow-ups |
| **Shift handoff** | Open alarms and incidents, active permits and LOTO, work in progress, temporary or abnormal configurations (e.g. "pump P2 out of service"), planned work next shift, items to watch |

## 7 · Energy and water efficiency in operations
| Operational decision | Efficiency effect | Guardrail |
|---|---|---|
| Raising the supply air or water temperature **within allowed limits** | More economiser/free-cooling hours, less chiller energy | Stay inside IT limits and dew-point margins |
| Fixing containment, adding blanking panels | Less bypass and recirculation, lower fan energy | — |
| Cleaning filters and strainers on schedule | Lower pump and fan energy | — |
| Running economisers instead of chillers when it's cold | Large energy savings | Climate-dependent |
| Using cooling towers vs dry coolers | Towers save energy but **use water**; dry coolers save water but **use more energy in heat** | A site-level trade-off (PUE vs WUE) |
| **Matching cooling to actual IT load** (no overcooling) | Lower energy | Keep redundancy |
| **Raising GPU utilisation** (fewer idle but powered GPUs) | More useful work per kWh | Coordinate with IT scheduling |

> [!IMPORTANT]
> Efficiency improvements must **never** compromise required equipment conditions, redundancy or safety. "Required conditions first, efficiency second."

## 8 · Preventive maintenance (PM)
- **What:** scheduled inspections, tests and servicing before failure. Examples: filter changes, coolant quality tests, UPS battery tests, generator load runs, **infrared (IR) thermography** of electrical joints, torque re-checks, pump bearing checks, valve exercising, sensor calibration.
- **Why:** catches **degrading conditions and trends** (a hot breaker joint, rising vibration, falling coolant inhibitor) before they cause outages. It also maintains warranty and compliance.
- **Related approaches:** **predictive** maintenance (trend and condition based) and **corrective** maintenance (after failure; more costly).
- Tracked in a **CMMS** with asset histories.

## 🎯 Traps
- "The reading is under the alarm limit, so it's fine": not if it's far from **baseline** or **trending** toward the limit.
- "The MOP step doesn't match what I see, so I'll adapt it": **stop and escalate**.
- "Raise the temperatures as high as possible to save energy": only within limits and margins.
- Forgetting to tell **IT** before isolating cooling or power that serves GPU racks.

## Check yourself
1. What's the difference between a trend and an alarm?
2. Give four things a MOP should contain.
3. A UPS in a 2N system shows side A at 58% load. Why is that a concern?
4. Before isolating CDU-C2 for planned maintenance, who must you communicate with, and why?
5. What can preventive maintenance detect that alarms might not?

<details><summary>Answers</summary>

1. A trend shows a value's change over time (slow drift). An alarm fires when a condition crosses a threshold. Trends can reveal problems before alarms.
2. Any four: scope, risks, prerequisites, approvals, step-by-step actions with hold points, verification, rollback plan, contacts.
3. If side B fails, side A must carry 100% of the load (about 116% of its capacity). It would overload and cascade, so redundancy is effectively lost.
4. IT/compute (to drain or migrate jobs on the affected racks), facility and mechanical owners, the change approvers, and possibly NOC, security and customers. The racks will lose cooling.
5. Slow degradation: hot electrical joints (IR thermography), worn bearings or vibration, clogging filters, coolant chemistry drift, weak batteries.
</details>
