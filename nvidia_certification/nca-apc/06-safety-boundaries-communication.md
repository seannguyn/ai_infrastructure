# APC D6 · Safety, Work Boundaries & Team Communication (15%)

> **Lab:** 🧪 [Lab 10 Ex 5 – Write an escalation, handoff and incident report](../labs/lab-10-facility-tabletop-exercises.md)
> **Official reading:** OSHA 29 CFR **1910.147** (Control of Hazardous Energy, i.e. lockout/tagout) · OSHA 29 CFR **1910.335** (Safeguards for Personnel Protection) · NIST SP 800-53 Rev. 5
> **Note:** the OSHA references are **US general-industry** rules. The exam gives you any jurisdiction-specific conditions it needs. In Australia the equivalents sit under the WHS Act and Regulations, AS/NZS 3000 (wiring rules) and AS/NZS 4836 (safe working on low-voltage installations).

## Objectives (paraphrased)
1. Explain the importance of site-specific safety requirements, permits, PPE, isolation practices and approved procedures.
2. Identify conditions that require stopping, protecting the area, avoiding adjustments and contacting an authorised role.
3. Use clear basic terminology to communicate the affected system, location, condition, time, status and immediate concern.
4. Explain the importance of current documents, revision status, labels, change control and accurate records.
5. Handle facility, customer, system and assessment information according to confidentiality and security requirements.

---

## 1 · Site safety essentials

| Element | What it is | Why it matters |
|---|---|---|
| **Site-specific safety requirements** | Rules for *this* site: induction, escorts, restricted zones, emergency procedures, muster points | Every site's hazards and procedures differ. General knowledge isn't enough |
| **Permits to work** | Written authorisation for hazardous work: **energised electrical work permit, hot work, confined space, working at height, line break (opening pressurised pipes)** | Makes sure hazards are assessed, controls are in place and the right people know |
| **PPE** | Personal protective equipment: safety glasses, gloves (incl. insulated or chemical), hearing protection (data halls are loud), safety footwear, hard hat, **arc-rated clothing and face shield** where required | The last line of defence. **Must match the hazard and the task's PPE category** |
| **Isolation practices: LOTO** | **Lockout/tagout**: controlling hazardous energy so equipment can't be energised or released while people work on it | Prevents electrocution, crush injuries, pressurised fluid release |
| **Approved procedures** | SOPs, MOPs, EOPs and permits, reviewed and authorised | Safe, repeatable, controlled work |

### Hazards in AI facilities
- **Electrical shock and arc flash/blast:** high-current distribution and DC busbars. **UPS batteries remain energised** even when the input is off, and capacitors hold charge.
- **Stored energy of all kinds:** electrical, **pressurised coolant**, springs, gravity (heavy racks and lifts), thermal (hot surfaces and fluids).
- **Liquid near electricity:** leaks, slips, conductive paths.
- **Chemicals:** glycol, water-treatment chemicals, battery electrolyte, refrigerants.
- **Mechanical:** fans, pumps, rotating equipment, pinch points.
- **Heavy equipment:** NVL72-class racks weigh about 1.4 t, with tipping, crushing and floor-loading risks.
- **Noise, heat stress, working at height, confined spaces** (e.g. tanks, pits).

### Lockout/tagout (OSHA 1910.147 concept) in eight steps
```mermaid
flowchart LR
  P[1 Prepare<br/>identify all energy sources] --> N[2 Notify<br/>affected people]
  N --> S[3 Shut down<br/>normal stop]
  S --> I[4 Isolate<br/>open disconnects, close valves]
  I --> L[5 Lock & tag<br/>personal lock + tag]
  L --> R[6 Release stored energy<br/>discharge, bleed, block]
  R --> V[7 Verify zero energy<br/>try / test before touch]
  V --> W[8 Work → restore<br/>remove locks only by owner]
```
- **One person, one lock, one key.** Only the person who applied a lock may remove it.
- **Verify** before touching: try the start control, and test for absence of voltage with a proven tester (live-dead-live).
- Liquid systems need isolation too: close and lock valves, then **bleed pressure** before breaking a line.

### 1910.335 safeguards (concept)
Use **PPE**, **insulated tools**, **protective shields and barriers**, and **safety signs, tags and barricades/attendants** to warn people and keep them away from electrical hazards.

### Electrical safety boundaries (NFPA 70E concept, US)
- **Qualified vs unqualified persons:** only qualified (trained, authorised) people work on or near exposed energised parts.
- **Arc flash boundary** and **limited / restricted approach boundaries** are shown on arc-flash labels, along with the incident energy (cal/cm²) and the PPE required.
- **De-energise first** is the rule. Energised work is the exception and needs a permit and justification.

## 2 · Stop-work conditions: Stop · Protect · Don't adjust · Contact

**Stop and escalate when you see:**
| Category | Examples |
|---|---|
| Immediate danger | Smoke, burning smell, arcing sound, fire alarm, injured person |
| Fluid near electricity | Leak alarm, visible coolant, water near power equipment |
| Damage | Damaged cables, cracked fittings, bent busway, crushed hoses, dropped equipment |
| Abnormal status | Alarms outside limits, UPS on battery or bypass, unexpected valve positions, unusual noise or vibration |
| Missing controls | No permit, no LOTO, missing or unclear labels, wrong document revision, missing PPE |
| Scope boundary | The task needs skills, access or authorisation you don't have |
| Changed conditions | The site doesn't match the MOP, drawings or briefing |
| Doubt | You aren't sure it's safe. **Every worker has stop-work authority** |

**Then:**
1. **Stop** the task. Don't start or continue.
2. **Protect the area**, *only if you can do so safely*: warn people, barricade or sign. Don't touch hazards.
3. **Avoid adjustments.** Don't reset breakers, close valves, change setpoints or silence alarms unless authorised.
4. **Contact the authorised role:** supervisor, system owner, on-call, EHS. Use emergency procedures for emergencies.
5. **Document** what you saw and did.

## 3 · Clear communication

Use the **six elements** the blueprint names, in plain words:

| Element | Good example | Poor example |
|---|---|---|
| **Affected system** | "CDU-C2 (liquid cooling, Row C)" | "The cooling thing" |
| **Location** | "Data Hall 2, Row C, between racks C05 and C06, floor level" | "Down there" |
| **Condition** | "Coolant dripping from the supply QD at rack C05; leak alarm active" | "Looks wet" |
| **Time** | "First observed 14:32" | "A while ago" |
| **Status** | "Still dripping; area coned off; no equipment touched; racks still running" | — |
| **Immediate concern** | "Risk of coolant reaching the C05 power shelf" | — |

**Communication practices:**
- **Closed-loop (read-back):** the receiver repeats the key facts back. "Confirming: CDU-C2, rack C05, active leak, area coned, 14:32."
- Use **equipment IDs** exactly as labelled, along with standard terms (supply/return, A/B feed, on battery, bypass).
- State **facts** (what you saw) separately from **assumptions**.
- Use the **agreed channel** (radio, phone, ticket) and escalation tree.

## 4 · Documents, revisions, labels, change control, records
| Item | Why it matters |
|---|---|
| **Current documents** | Old drawings or procedures may show equipment or steps that no longer exist, which leads to wrong isolations |
| **Revision status** | Always check the revision letter or number and date. Use only the **current approved** revision; mark superseded copies |
| **Labels** | Operators act on labels in emergencies. A wrong label means a wrong breaker or valve. Report missing or incorrect labels |
| **Change control** | Every change to equipment, configuration or setpoints goes through review and approval, so its impact is understood and documents are updated |
| **Accurate records** | Test results, readings, work orders and as-builts form the facility's memory. Inaccurate records cause future mistakes |

## 5 · Confidentiality and security
| Information type | Handle by |
|---|---|
| **Facility information** (layouts, one-lines, security systems, capacities) | Share only with people authorised and needing to know. These are attractive to attackers |
| **Customer information** (who is in which hall, what equipment, workloads) | Strict confidentiality and NDAs. Never discuss off-site or on social media |
| **System information** (credentials, network addresses, BMS access, configurations) | Never share credentials. Follow access-control policies. Report suspected compromise |
| **Assessment information** (exam content) | The certification's exam content is confidential. Don't share questions |
| **Photos and recordings** | Only where permitted. Many sites prohibit photography |
| **Physical security** | Badge in individually (**no tailgating**), escort visitors, challenge unknown people, secure doors and racks |

**NIST SP 800-53** is a catalogue of security and privacy controls. Relevant families include **Access Control (AC)**, **Physical and Environmental Protection (PE)**, **Media Protection (MP)**, **Configuration Management (CM)**, **Incident Response (IR)** and **Awareness and Training (AT)**.

## 🎯 Traps
- "Silence the alarm so you can think": no. Acknowledge only per procedure, and escalate.
- "Someone else's lock is on the breaker and they've gone home, so cut it off": **never**. Follow the site's formal lock-removal procedure.
- "The drawing is a bit old but close enough": no. Get the current revision.
- Posting a "cool data center photo" on social media breaches confidentiality and security.
- PPE doesn't make hazardous work safe on its own. **Isolation and procedures come first.**

## Check yourself
1. Put the LOTO steps in order: verify, isolate, notify, lock & tag, release stored energy, prepare, shut down.
2. List the six elements of a clear condition report.
3. You arrive to do a task and the MOP revision on the work pack is older than the one on the document system. What do you do?
4. A visitor without a badge follows you through a secure door. What should happen?
5. Why do UPS systems remain hazardous even when their input breaker is open?

<details><summary>Answers</summary>

1. Prepare → notify → shut down → isolate → lock & tag → release stored energy → verify.
2. Affected system, location, condition, time, status, immediate concern.
3. **Stop**: don't work from the superseded revision. Obtain the current approved MOP and confirm with the supervisor or owner.
4. **Prevent tailgating**: politely challenge the person, don't let them in, and report to security per site policy.
5. Batteries store energy and capacitors hold charge, so outputs and DC buses can stay live. Stored energy must be isolated and verified before work.
</details>

## References
- OSHA 29 CFR 1910.147: https://www.osha.gov/laws-regs/regulations/standardnumber/1910/1910.147
- OSHA 29 CFR 1910.335: https://www.osha.gov/laws-regs/regulations/standardnumber/1910/1910.335
- NIST SP 800-53 Rev. 5: https://csrc.nist.gov/pubs/sp/800/53/r5/upd1/final
