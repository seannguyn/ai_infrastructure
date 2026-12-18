# NCA-APC · AI Power and Cooling (Associate)

## Exam facts
| | |
|---|---|
| Code | **NCA-APC** |
| Format | 50 questions · **60 minutes** · **pass/fail** · English |
| Price | $125 |
| Validity | 2 years; recertify by retaking the exam |
| Audience | Tradespeople, apprentices, installers, technicians, facilities staff, contractors, commissioning support, project personnel. IT people moving into AI factories benefit too |
| Prerequisites | No AI data center experience needed. Helpful: general technical or worksite familiarity, basic power and cooling component knowledge, ability to read simple diagrams, labels and status indicators |
| What it is **not** | It does **not** replace trade qualifications, role-specific training or site authorisation |
| Style | Tests **reading supplied information, recognising conditions, and choosing the correct escalation**. It does **not** test calculations or design selection |
| Training (official) | *Electrical and Liquid Cooling Installation* and *MGX Physical Installation* (self-paced; marked "coming soon" when checked) |
| Practice | The official page has **Practice Questions (Learning Mode)**, so do them |
| Register | Certiverse: https://www.certiverse.com/#/checkout/nvidia/store-exam/NCA-APC |

> [!IMPORTANT]
> **The APC mindset:** you are the person who **notices, reads, compares, protects and escalates**. You are not the person who redesigns, resets or "just fixes it". When in doubt, the right answer is usually to **stop, don't adjust, protect the area if it's safe, document, and contact the authorised owner.**

## Blueprint → notes map

| Domain | Weight | ≈ Qs | Note | Fundamentals | Lab |
|---|---|---|---|---|---|
| 1 · AI Factory Fundamentals | 14% | 7 | [01-ai-factory-fundamentals.md](01-ai-factory-fundamentals.md) | [F09](../00-fundamentals/09-ai-factory-and-facilities.md), [F03](../00-fundamentals/03-nvidia-hardware-platforms.md) | — |
| 2 · Power Infrastructure Awareness | 18% | 9 | [02-power-infrastructure.md](02-power-infrastructure.md) | [F07](../00-fundamentals/07-electrical-power-fundamentals.md) | 🧪 [10](../labs/lab-10-facility-tabletop-exercises.md) Ex 1, 🧪 [09](../labs/lab-09-power-thermal-telemetry.md) |
| 3 · Cooling & Mechanical Infrastructure Awareness | 17% | 8–9 | [03-cooling-mechanical.md](03-cooling-mechanical.md) | [F08](../00-fundamentals/08-cooling-thermal-fundamentals.md) | 🧪 [10](../labs/lab-10-facility-tabletop-exercises.md) Ex 2 |
| 4 · Installation, Integration & Commissioning Awareness | **21%** | 10–11 | [04-installation-commissioning.md](04-installation-commissioning.md) | [F09](../00-fundamentals/09-ai-factory-and-facilities.md) | 🧪 [10](../labs/lab-10-facility-tabletop-exercises.md) Ex 4 |
| 5 · Operations & Maintenance Awareness | 15% | 7–8 | [05-operations-maintenance.md](05-operations-maintenance.md) | [F11](../00-fundamentals/11-operations-and-monitoring.md) | 🧪 [10](../labs/lab-10-facility-tabletop-exercises.md) Ex 3, 5, 6 |
| 6 · Safety, Work Boundaries & Team Communication | 15% | 7–8 | [06-safety-boundaries-communication.md](06-safety-boundaries-communication.md) | [F11 §6](../00-fundamentals/11-operations-and-monitoring.md#6-incidents-records-and-handoffs) | 🧪 [10](../labs/lab-10-facility-tabletop-exercises.md) Ex 5 |

**Weighting insight:** Domain 4 (commissioning) is the **largest** at 21%, and it is the one that IT people know least. Spend extra time there.

## Readiness checklist

**D1 · AI factory**
- [ ] Explain what an AI factory is and why it needs specialised facility infrastructure
- [ ] Name the major facility systems (power, cooling, mechanical, controls, monitoring, heat rejection)
- [ ] Explain why dense AI equipment raises the stakes for capacity, cooling, coordination, monitoring and availability
- [ ] Match an issue to the right role or owner
- [ ] Explain awareness vs competence vs authorisation vs design authority

**D2 · Power**
- [ ] Identify on a diagram: source, switchgear, generator, UPS/BESS, distribution, PDU/busway, rack connection
- [ ] Explain backup power, redundancy (N+1, 2N), separation (A/B) and monitoring, without calculating
- [ ] Explain how density affects capacity, routing, space, access, support and cooling coordination
- [ ] Read labels, simplified one-lines, status indicators, capacity statements and limits
- [ ] Recognise electrical warnings, alarms and abnormal states, and pick the escalation

**D3 · Cooling**
- [ ] Trace heat from chip → room / liquid loop → facility → heat rejection
- [ ] Distinguish air cooling, DLC and facility heat rejection
- [ ] Explain the purpose of fans, pumps, piping, valves, manifolds, CDUs, heat exchangers, chillers and cooling towers
- [ ] Explain why temperature, flow, pressure, coolant quality, leak detection, condensation and drainage matter
- [ ] Read cooling labels, flow diagrams, statuses, limits, leak alarms and maintenance notices
- [ ] Recognise cooling warnings, leaks and abnormal states, and pick the escalation

**D4 · Installation & commissioning**
- [ ] List cross-trade coordination points (routes, supports, clearances, access, containment, drainage, labelling, cleanliness, sensors, sequence)
- [ ] Recognise readiness prerequisites before energising, filling, starting, testing or handover
- [ ] Explain visual inspection → prefunctional → functional → integrated testing
- [ ] Identify objective evidence of completion (checklists, readings, labels, photos, test records, deficiency logs, approvals)
- [ ] Explain point naming, sensors, alarms, controls visibility and communication paths before handover
- [ ] Choose the right response when something is missing (document, test result, label, owner, approval)

**D5 · Operations & maintenance**
- [ ] Explain dashboards, alarms, trends, logs, rounds and status indicators
- [ ] Compare a reading with a range, limit or baseline, and know when to escalate
- [ ] Explain why maintenance, isolation, shutdown, restart and changes need planning, authorisation, communication and rollback
- [ ] Explain SOP vs MOP (and EOP)
- [ ] Describe interdependencies and cross-system symptoms
- [ ] List what goes into an incident report, work record, shift handoff or escalation
- [ ] Describe how operations affect energy and water efficiency
- [ ] Explain the role of preventive maintenance

**D6 · Safety & communication**
- [ ] Explain site safety requirements, permits, PPE, isolation (LOTO) and approved procedures
- [ ] Identify stop-work conditions
- [ ] Communicate clearly: system, location, condition, time, status, immediate concern
- [ ] Explain current documents, revision status, labels, change control and records
- [ ] Handle information according to confidentiality and security rules

## Files in this folder
- [cheatsheet.md](cheatsheet.md): the one-page review
- [practice-questions.md](practice-questions.md): 50 original scenario questions with explanations
