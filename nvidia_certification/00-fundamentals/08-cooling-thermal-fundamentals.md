# 08 · Cooling & Thermal Fundamentals

> **Used by:** NCA-APC Domain 3 (17%) and parts of 4–6 · NCA-AIIO 2.3, 2.6 · NCP-AII (site readiness)
> **Your notes:** [`../../DataCenterPower.md` §3](../../DataCenterPower.md) (cooling paradigms)
> **Labs:** 🧪 [Lab 09 – Power & thermal telemetry](../labs/lab-09-power-thermal-telemetry.md) · 🧪 [Lab 10 – Facility tabletop](../labs/lab-10-facility-tabletop-exercises.md)

## Learning objectives
- Explain why **every watt of IT power becomes a watt of heat**, and convert between W, BTU/h and tons.
- Trace the **heat path** from GPU to atmosphere for air-cooled and liquid-cooled systems.
- Distinguish air cooling, rear-door heat exchangers, direct liquid cooling (DLC), immersion, and facility heat rejection.
- Name the purpose of fans, pumps, valves, manifolds, CDUs, heat exchangers, chillers, cooling towers and dry coolers.
- Explain why temperature, flow, pressure, coolant quality, leak detection, condensation and drainage matter.
- Define PUE and WUE and explain the energy vs water trade-off.

---

## 1. The physics in five facts

1. **Energy is conserved.** Essentially 100% of the electrical power a server draws becomes heat. A 132 kW rack is a 132 kW heater.
2. **Heat moves from hot to cold** by conduction (through solids), convection (carried by a moving fluid) and radiation.
3. **Heat carried by a fluid:** **Q = ṁ × cₚ × ΔT**, where ṁ is the mass flow rate, cₚ the specific heat and ΔT the temperature rise.
   - At a fixed heat load, **lower flow means higher ΔT**, and **higher flow means lower ΔT**.
4. **Water is a far better coolant than air.** Per unit volume, water carries about **3,500× more heat** per °C than air (4,180 vs 1.2 kJ/m³·K). That is why liquid cooling scales to 100+ kW racks and air doesn't.
5. **Unit conversions:**
   - 1 kW = **3,412 BTU/h**
   - 1 refrigeration ton = 12,000 BTU/h = **3.517 kW**
   - °F = °C × 9/5 + 32
   - A temperature *difference* of 1 °C = 1.8 °F

### Worked numbers (for intuition)
| Case | Calculation | Result |
|---|---|---|
| Airflow to cool a **40 kW** rack at ΔT 11 °C (20 °F) | ṁ = 40 / (1.005 × 11) ≈ 3.6 kg/s of air ≈ 3.0 m³/s | **≈ 6,400 CFM**. That is a hurricane through one rack, which is why air hits a wall |
| Water flow to remove **100 kW** at ΔT 10 °C | ṁ = 100 / (4.18 × 10) ≈ 2.4 kg/s | **≈ 143 L/min** (~38 US GPM) through a pipe a few cm across |
| Rule of thumb for water at ΔT 10 °C | 60 / (4.18 × 10) | **≈ 1.4 L/min per kW** (glycol mixes need slightly more) |

---

## 2. The heat path

```mermaid
flowchart LR
  subgraph IT["IT equipment"]
    CHIP[GPU / CPU die] --> TIM[Thermal interface] --> CP[Cold plate<br/>or heat sink]
  end
  CP -->|liquid TCS loop| CDU[CDU<br/>liquid-to-liquid HX]
  CP -->|air| ROOM[Room air<br/>hot aisle]
  ROOM --> CRAH[CRAH / in-row / RDHx]
  CDU -->|facility water FWS| PLANT[Central plant]
  CRAH -->|chilled water| PLANT
  PLANT --> REJ[Heat rejection<br/>chiller + cooling tower<br/>or dry cooler]
  REJ --> ATM[Atmosphere<br/>or heat reuse]
```

Every hop has a **ΔT**, needs **flow**, and can **fail**. Operations watches the temperatures, flows and pressures at each hop.

---

## 3. Air cooling

| Element | Purpose |
|---|---|
| **Hot aisle / cold aisle** | Racks face front-to-front and back-to-back, so cold supply air and hot exhaust stay apart |
| **Containment** | Physical barriers stop hot and cold air from mixing. **Cold-aisle containment (CAC)** encloses the cold aisle. **Hot-aisle containment (HAC)** encloses the hot aisle and ducts it back to the cooling units |
| **Blanking panels, brush grommets** | Close gaps in racks and floors so air can't bypass or recirculate. Cheap and very effective |
| **Raised floor vs slab** | Older halls supply cold air through perforated tiles. Modern AI halls are often on a slab with overhead services and in-row or fan-wall cooling |
| **CRAC** (Computer Room Air Conditioner) | A self-contained unit with its own compressor and refrigerant (DX) |
| **CRAH** (Computer Room Air Handler) | Fans + a **chilled-water** coil. The heat goes to the facility water |
| **In-row coolers** | Cooling units placed between racks, close to the heat |
| **Rear-door heat exchanger (RDHx)** | A water coil on the back door of the rack. **Passive** versions rely on server fans; **active** versions add fans. Handles roughly 30–50+ kW |
| **Fan walls** | Large banks of fans that push air through the hall |

**ASHRAE TC 9.9 air guidance** (IT inlet temperature):
- **Recommended: 18–27 °C (64–81 °F).**
- Allowable ranges depend on equipment class: A1 15–32 °C, A2 10–35 °C, A3 and A4 are wider.
- A newer **H1** class covers high-density equipment and recommends a narrower 18–22 °C.
- Humidity is managed through **dew point**: too dry risks static, too wet risks condensation.

**Air cooling limit:** roughly **15–20 kW per rack** in typical halls, and up to about 40 kW with good containment or RDHx. DGX H100 racks at about 40 kW sit at the edge. Blackwell NVL72 racks at 120+ kW **require liquid**.

---

## 4. Liquid cooling

### Direct liquid cooling (DLC), also called direct-to-chip
- **Cold plates** sit on the GPUs, CPUs and sometimes switches and memory. Coolant flows through micro-channels inside them.
- **Single-phase** DLC keeps the coolant liquid (water or PG25), and this is the mainstream approach. **Two-phase** uses a refrigerant that boils at the chip. It is emerging.
- **Hybrid racks** send most heat (the GPUs and CPUs) to liquid. The remainder (PSUs, drives, NICs) still goes to air, so the hall still needs some air cooling.

### Loops and the CDU
```mermaid
flowchart LR
  subgraph TCS["TCS: Technology Cooling System (secondary loop)"]
    CP1[Cold plates in servers] --> MAN[Rack manifolds<br/>+ quick disconnects] --> CDU1
    CDU1 --> MAN
  end
  subgraph CDU1["CDU: Coolant Distribution Unit"]
    PUMP[Pumps, redundant] --- HX[Plate heat exchanger] --- FILT[Filters] --- SENS[Temp/flow/pressure sensors]
  end
  subgraph FWS["FWS: Facility Water System (primary loop)"]
    HX --> PLANT[Chillers / cooling towers / dry coolers] --> HX
  end
```

| Term | Meaning |
|---|---|
| **TCS** | Technology Cooling System: the **secondary** loop between the CDU and the IT cold plates. It is a clean, controlled, filtered coolant |
| **FWS** | Facility Water System: the **primary** loop between the CDU and the central plant |
| **CDU** | Coolant Distribution Unit. It **isolates** the clean TCS from facility water through a heat exchanger, **pumps** the coolant, **controls supply temperature and pressure**, **filters** it, and monitors everything |
| **Liquid-to-liquid (L2L) CDU** | Rejects heat into facility water. Can be in-row or in-rack, sized from about 100 kW to MW |
| **Liquid-to-air (L2A) CDU / sidecar** | Rejects heat into room air through a radiator and fans. Used to **retrofit** liquid-cooled racks into air-cooled halls |
| **Manifold** | Distribution pipes in the rack, with supply and return headers and a branch to each tray |
| **Quick disconnects (QDs)** | Dripless couplings, so trays can be removed without draining the loop |
| **Coolant** | Treated water, or **PG25** (25% propylene glycol: freeze and microbial protection, slightly worse heat transfer) with corrosion inhibitors |

**ASHRAE liquid classes** (facility water supply temperature): **W17, W27, W32, W40, W45, W+**. A higher class means warmer water is acceptable.
**Warm-water cooling** (supply around 30–45 °C, depending on the platform) lets you reject heat **without mechanical chillers** for much of the year. That cuts energy use and PUE.

### Immersion cooling
- **Single-phase:** servers are submerged in a dielectric oil and the fluid is pumped through a heat exchanger.
- **Two-phase:** the fluid boils at the chips and condenses on a coil.
- It reaches extreme density and needs no fans, but it brings serviceability, materials-compatibility and fluid-cost challenges. NVIDIA's mainstream platforms use **DLC cold plates**.

---

## 5. Facility heat rejection (the central plant)

| Equipment | How it works | Pros | Cons |
|---|---|---|---|
| **Chiller** (air- or water-cooled) | A refrigeration cycle (compressor, evaporator, condenser) makes cold water | Works in any climate, precise | **Large energy user** |
| **Cooling tower** | **Evaporates** a small fraction of water to cool the rest. Open or closed circuit | Very energy-efficient | **Consumes water**, needs water treatment, Legionella control |
| **Dry cooler** | Fans blow ambient air over a coil, like a car radiator | **No water use** | Can't cool below ambient air temperature, so it struggles on hot days |
| **Adiabatic cooler** | A dry cooler with evaporative pre-cooling on hot days | A balance of water and energy | Some water use |
| **Economiser ("free cooling")** | Uses cold outside air or water directly and bypasses the chillers | Large energy savings | Depends on climate |
| **Heat reuse** | Exports waste heat (e.g. district heating) | Sustainability | Needs a nearby heat customer |

---

## 6. Why each parameter matters

| Parameter | Why it matters | What "bad" looks like |
|---|---|---|
| **Supply temperature** | The equipment is rated for a range. Too hot means GPU throttling and shutdown | Supply above the high limit |
| **Return temperature / ΔT** | Shows how much heat is being picked up. A sudden change signals a flow or load problem | ΔT too high (low flow) or too low (bypass, idle) |
| **Flow rate** (L/min, GPM) | Too little flow means hot spots and throttling | Low-flow alarm, pump failure |
| **Pressure / differential pressure** | Drives the flow. A high ΔP across a filter means it is clogged; a sudden drop can mean a leak | Abnormal ΔP, pressure loss |
| **Coolant quality** (pH, conductivity, inhibitor level, bacteria, particles) | Prevents **corrosion, fouling and clogging** of micro-channel cold plates | Discoloured coolant, high particle count, failed lab test |
| **Cleanliness** (flushing, filtration) | Construction debris destroys cold plates and QDs | Debris in strainers after fill |
| **Leak detection** | Water near electronics is a fire and short-circuit risk. Uses rope or spot sensors, drip trays, sensors in CDUs and racks | Leak alarm, visible drops |
| **Condensation / dew point** | Pipes colder than the room's dew point **sweat** | Supply temperature below the room dew point, insulation missing |
| **Drainage** | Somewhere for leaks and maintenance water to go safely | Blocked drains, no drip trays |
| **Fan speed (air)** | Rising fan speed means rising inlet temperature or a blockage | Fans at maximum, fan failure alarm |

---

## 7. Components quick reference

| Component | Purpose |
|---|---|
| **Fan** | Moves air across heat sinks or coils |
| **Pump** | Moves liquid, often with a **VFD** (variable speed) and N+1 redundancy |
| **Piping** | Carries coolant. Must be the right material, insulated, supported and labelled (flow direction, supply or return) |
| **Isolation valve** | Shuts off flow so a section can be serviced |
| **Balancing valve** | Sets the right flow share to each branch |
| **Control valve** | Modulates flow automatically from the BMS or CDU controller |
| **Check valve** | Prevents backflow |
| **Pressure relief valve** | Protects against over-pressure |
| **Strainer / filter** | Catches particles. ΔP rises as it clogs |
| **Expansion tank** | Absorbs volume changes as coolant temperature changes |
| **Air separator / vent** | Removes trapped air (air pockets block flow and cause pump cavitation) |
| **Heat exchanger (plate)** | Transfers heat between two fluids without mixing them |
| **Sensors** | Temperature, pressure, flow, leak, conductivity. They feed the BMS and alarms |

---

## 8. Efficiency metrics

| Metric | Formula | Good value | Notes |
|---|---|---|---|
| **PUE** (Power Usage Effectiveness) | Total facility power ÷ IT power | 1.0 is ideal. Modern hyperscale sites run about **1.1–1.2**; legacy enterprise sites 1.5–2.0 | Lower is better. Liquid and warm water help |
| DCiE | 1 ÷ PUE (as a %) | e.g. 83% at PUE 1.2 | The inverse of PUE |
| **WUE** (Water Usage Effectiveness) | Annual site water (L) ÷ IT energy (kWh) | Lower is better. Near 0 with dry coolers | Evaporative cooling trades water for energy |
| CUE | CO₂ emissions ÷ IT energy | — | Depends on the grid mix |
| ERE | (Total − reused energy) ÷ IT | < PUE if heat is reused | Rewards heat reuse |

🎯 **Exam lens:** operational choices change efficiency. Raising supply temperature within limits, fixing containment and blanking gaps, keeping filters clean, using economisers, and matching cooling to load all cut energy. **Required equipment conditions always come first**, so never trade safety or reliability for PUE.

---

## 9. Cooling alarms and awareness-level responses

| Observation | Possible meaning | Response (awareness level) |
|---|---|---|
| Leak alarm or visible fluid | Coolant leak | **Do not touch electrical equipment.** Keep clear, protect the area if it's safe, notify the authorised mechanical or facilities owner immediately, and follow the site leak procedure |
| CDU low-flow or pump-fail alarm | Pump or flow problem; IT will overheat | Escalate immediately. Note the CDU ID, readings and time |
| High supply temperature | Plant or CDU issue | Compare with the supplied limits and escalate |
| High filter ΔP | Clogged strainer | Report for maintenance under a work order |
| Condensation on pipes | Supply below dew point, or missing insulation | Report. Don't adjust setpoints yourself |
| Hot aisle temperature rising, fans at maximum | Airflow or cooling issue | Report. Check for obvious obstructions **without** changing configuration |
| GPU thermal throttling across many nodes | Likely a facility-side cooling problem | Correlate in monitoring and escalate to facilities and the compute team |

---

## Check yourself
1. Why can't a 120 kW rack be cooled by air alone?
2. What is the difference between the TCS and FWS loops, and what sits between them?
3. Which heat-rejection option uses no water, and when does it struggle?
4. Why does dew point matter for a liquid-cooled hall?
5. A site's PUE is 1.25. If the IT load is 8 MW, what is the total facility power?

<details><summary>Answers</summary>

1. Air's low heat capacity would require enormous airflow (tens of thousands of CFM per rack) with impractical fan power, noise and velocity. Water carries about 3,500× more heat per volume.
2. TCS is the secondary loop: clean coolant to the cold plates. FWS is the primary loop to the central plant. The **CDU** (heat exchanger + pumps + filters + controls) sits between them and keeps them separate.
3. A **dry cooler**. It can't cool below ambient temperature, so it struggles on hot days. Warm-water cooling helps.
4. Surfaces colder than the dew point collect condensation, and water drips onto electronics. Keep supply temperatures above the dew point, or insulate.
5. 8 MW × 1.25 = **10 MW** (2 MW of overhead).
</details>

## References
- NVIDIA DGX SuperPOD design guide, cooling and airflow optimisation: https://docs.nvidia.com/dgx-superpod/design-guides/dgx-superpod-data-center-design-h100/latest/cooling.html
- ASHRAE TC 9.9 white paper, *Water-Cooled Servers*: https://www.ashrae.org/File%20Library/Technical%20Resources/Bookstore/WhitePaper_TC099-WaterCooledServers.pdf
- NVIDIA Mission Control, BMS integration and leak detection: https://docs.nvidia.com/mission-control/docs/nmc-software-installation-guide/2.0.0/integration-of-bms-with-bcm.html
- ASHRAE AI Data Center Framework, energy and thermal efficiency: https://www.ashrae.org/technical-resources/ai-data-center-framework/energy-and-thermal-efficiency
