# APC D3 · Cooling & Mechanical Infrastructure Awareness (17%)

> **Deep dive first:** [F08 Cooling & thermal fundamentals](../00-fundamentals/08-cooling-thermal-fundamentals.md)
> **Lab:** 🧪 [Lab 10 Ex 2 – Trace the heat path, read a CDU panel](../labs/lab-10-facility-tabletop-exercises.md)
> **Official reading:** DSX facilities reference design · DGX GB rack-scale hardware · ASHRAE *Water-Cooled Servers* white paper · Mission Control *BMS integration and leak detection* · SuperPOD *Cooling and airflow optimisation*

## Objectives (paraphrased)
1. Follow the path of heat from AI equipment through the room, liquid loop, facility system and heat-rejection equipment.
2. Distinguish air cooling, direct liquid cooling and facility heat rejection at a conceptual level.
3. Identify the purpose of fans, pumps, piping, valves, manifolds, CDUs, heat exchangers, chillers and cooling towers in context.
4. Recognise why temperature, flow, pressure, water/coolant quality and cleanliness, leak detection, condensation control and drainage matter.
5. Read basic supplied cooling information: labels, flow diagrams, status indications, limits, leak alarms, maintenance notices.
6. Recognise cooling and mechanical warnings, leaks, abnormal status, damage or scope boundaries, and choose the correct escalation.

---

## 1 · The heat path (say it in one breath)

> **GPU → cold plate → TCS coolant → rack manifold → CDU heat exchanger → facility water (FWS) → chiller / cooling tower / dry cooler → atmosphere.**
> The residual heat from PSUs, NICs and drives goes **→ room air → CRAH / in-row / rear-door coil → facility water → heat rejection**.

```mermaid
flowchart LR
  GPU[GPU/CPU] --> CP[Cold plate]
  CP --> TCS[TCS loop<br/>rack manifold + QDs]
  TCS --> CDU[CDU<br/>pumps + HX + filters]
  CDU --> FWS[Facility water loop]
  FWS --> REJ[Chiller / cooling tower / dry cooler]
  REJ --> AIR[Atmosphere]
  PSU[PSUs, NICs, drives] --> ROOM[Room air] --> CRAH[CRAH / RDHx] --> FWS
```

## 2 · Air vs DLC vs facility heat rejection
| | **Air cooling** | **Direct liquid cooling (DLC)** | **Facility heat rejection** |
|---|---|---|---|
| Where | In the room/rack | On the chip (cold plates), in the rack | Outside, on the roof, in the yard, in the plant room |
| Medium | Air | Coolant (treated water / PG25) | Facility water → outside air (± evaporation) |
| Key equipment | Fans, CRAH/CRAC, containment, RDHx | Cold plates, manifolds, QDs, **CDUs** | **Chillers, cooling towers, dry coolers** |
| Handles | Up to ~15–40 kW per rack | 100+ kW per rack (NVL72) | The whole site's heat |
| Role | Removes residual heat in DLC halls | Removes most of the heat in AI racks | The final destination for **all** heat |

## 3 · Component purposes (in context)
| Component | Purpose in an AI hall |
|---|---|
| **Fans** | Move air through servers, CRAHs and dry coolers |
| **Pumps** | Circulate coolant in the TCS (inside the CDU) and in the FWS. Usually redundant (N+1) |
| **Piping** | Carries supply (cold) and return (warm) coolant. **Labelled with fluid and flow direction** |
| **Valves** | **Isolation** (shut off for service), **balancing** (set the flow split), **control** (automatic modulation), **check** (stop backflow), **relief** (over-pressure protection) |
| **Manifolds** | Distribute coolant from the CDU to each server tray in a rack (supply and return headers) |
| **Quick disconnects (QDs)** | Dripless couplings that connect trays to manifolds |
| **CDU** | **Separates** the clean IT loop from facility water, **pumps** and **filters** coolant, **controls** supply temperature and pressure, **monitors and alarms** |
| **Heat exchanger** | Transfers heat between two fluids without mixing them (the plate HX inside the CDU) |
| **Chiller** | Mechanically refrigerates facility water. Energy-intensive |
| **Cooling tower** | Cools water by evaporation. Energy-efficient but **uses water** |
| **Dry cooler** | Cools with ambient air only. **No water use**; limited on hot days |
| **Strainers / filters** | Catch debris that would clog cold-plate micro-channels |
| **Leak detection** | Rope or spot sensors, drip trays, sensors in CDUs and racks, wired to the BMS |

## 4 · Why each parameter matters
| Parameter | Why it matters | Abnormal sign |
|---|---|---|
| **Temperature** (supply / return) | The IT gear has a supply-temperature limit. Too hot → GPU throttling or shutdown | Supply above limit; unusual ΔT |
| **Flow** | Not enough flow → hot spots, overheating | Low-flow alarm; pump failed |
| **Pressure** | Drives flow. Too high → stress on fittings. A drop → possible leak or air. High ΔP across a filter → clogged | Pressure out of range; rising filter ΔP |
| **Coolant quality** | Wrong pH, low inhibitor or bacteria → **corrosion, fouling, clogging** | Failed water test; discoloured fluid |
| **Cleanliness** | Construction debris destroys QDs and cold plates. Flush before connecting IT | Debris in strainers after fill |
| **Leak detection** | Liquid + electricity = hazard. Early detection limits damage | Leak alarm, wet floor, drips |
| **Condensation control** | Surfaces below the **dew point** sweat and drip onto equipment | Water beads on pipes; missing insulation |
| **Drainage** | Somewhere safe for leaks and maintenance fluid to go | Blocked drains; no drip tray |

## 5 · Reading supplied cooling information

### A CDU status panel (example)
```
CDU-C2   Mode: AUTO   Pumps: P1 RUN / P2 STANDBY
TCS Supply 32.4 °C (SP 30.0, High Alarm 35.0)
TCS Return 41.9 °C   Flow 410 L/min (Low Alarm 350)
Filter ΔP 0.9 bar (Service at 1.0)   Leak: NORMAL
FWS Supply 27.1 °C
```
How to read it:
- **Pumps:** one running and one in standby, so redundancy is available ✅.
- **Supply 32.4 °C:** above the setpoint (30.0) but below the high alarm (35.0). **Abnormal but not alarming.** Check the trend and notify the owner per the procedure if it's rising.
- **Flow 410 L/min:** above the low alarm (350) ✅.
- **Filter ΔP 0.9 bar:** approaching the service threshold of 1.0. **Raise a maintenance request.**
- **Leak: NORMAL** ✅.

### Labels and diagrams
- Pipe labels show **fluid** (e.g. "TCS SUPPLY PG25") and a **flow-direction arrow**.
- Valve tags (e.g. "V-C2-03, NO") give an **ID** and **normal position** (NO = normally open, NC = normally closed).
- Flow diagrams (P&IDs) show equipment, valves, sensors and flow paths. Follow the arrows from source to load and back.
- **Maintenance notices** (e.g. "CDU-C2 P2 out of service, redundancy lost until 16:00") tell you what's temporarily abnormal and who owns it.

## 6 · Warnings, leaks, abnormal status: what to do
| Situation | Correct response |
|---|---|
| **Leak alarm or visible coolant** | Keep clear of energised equipment. **Don't touch electrical gear or wipe near live parts.** Protect the area (barrier or signage) only if safe. Notify the authorised mechanical/facilities owner immediately and follow the site leak procedure. Record the location, time and what you saw |
| **CDU pump failure / low flow** | Escalate immediately (this is urgent for liquid-cooled racks). Note the CDU ID and readings. IT may need to drain jobs |
| **Supply temperature above limit** | Escalate to mechanical and facilities. Inform the IT/compute team (GPUs may throttle) |
| **Condensation on pipes** | Report. Don't change setpoints yourself |
| **High filter ΔP** | Report or raise a maintenance work order |
| **Valve found in the wrong position vs its tag** | **Don't operate it.** Report it. It may be deliberate, under a MOP |
| **Damaged hose, kinked line, missing insulation, loose support** | Report to the mechanical owner |
| **Task requires opening a pressurised loop and you aren't authorised** | Outside your scope. Stop and escalate |

## 🎯 Traps
- "Close the nearest valve to stop the leak" is usually **wrong** for an awareness-level worker, because isolation can starve other racks. Follow the procedure and escalate to the authorised owner.
- "Lower the supply-temperature setpoint to fix condensation" is wrong. Lower temperatures make condensation *worse*, and setpoint changes are not yours to make.
- "Cooling towers use no water" is wrong. They **evaporate** water. Dry coolers use none.
- A CDU is not a chiller. The CDU **exchanges** heat between loops; a chiller **refrigerates**.

## Check yourself
1. Trace the heat path for a DLC GPU from chip to atmosphere.
2. What three things does a CDU do besides moving coolant?
3. Why must the TCS be flushed and cleaned before IT equipment is connected?
4. A filter ΔP reading is rising steadily but below its alarm. What do you do?
5. Which heat-rejection equipment uses the most water? Which uses none?

<details><summary>Answers</summary>

1. GPU → cold plate → TCS coolant → manifold → CDU heat exchanger → facility water → chiller / cooling tower / dry cooler → atmosphere.
2. It **separates** the IT loop from facility water (heat exchanger), **filters** coolant, **controls** supply temperature and pressure, and **monitors and alarms**. Pumping redundancy is a bonus.
3. Construction debris and contaminants can clog cold-plate micro-channels and damage QDs and pumps.
4. Treat it as an abnormal trend and **raise a maintenance request / notify the owner** per the procedure before it reaches the alarm.
5. **Cooling towers** (evaporative) use the most. **Dry coolers** use none.
</details>
