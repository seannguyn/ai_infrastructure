#!/usr/bin/env python3
"""
GPU -> server -> rack -> facility calculator (Lab 09). Runs anywhere (no GPU, stdlib only).

The NCA-APC exam is awareness-level and has no calculations. This tool builds the *intuition*
behind the numbers you will read about: why AI racks need liquid cooling, why PUE matters,
and how much water flow a rack of GPUs needs.

Examples:
  python3 facility_calc.py --preset hgx-h100 --racks 32
  python3 facility_calc.py --preset gb200-nvl72 --racks 8 --pue 1.15
  python3 facility_calc.py --server-kw 10.2 --servers-per-rack 4 --racks 100 --liquid-fraction 0
"""
import argparse

# Rough, public ballpark figures, good for intuition and NOT for design. Check vendor docs.
PRESETS = {
    # name: (server_kw, servers_per_rack, liquid_fraction, note)
    "hgx-h100":    (10.2, 4, 0.0, "8x H100 SXM air-cooled server, ~10.2 kW max; 4 per rack is a common dense layout"),
    "hgx-b200":    (14.3, 4, 0.0, "8x B200 air-cooled server, ~14 kW max (liquid versions exist)"),
    "gb200-nvl72": (132.0, 1, 0.85, "one NVL72 rack treated as one 'server': ~120-132 kW, mostly direct-to-chip liquid"),
}

CP_WATER = 4.186     # kJ/(kg*K)
RHO_WATER = 1.0      # kg/L (close enough for intuition; glycol mixes differ)
CP_AIR = 1.005       # kJ/(kg*K)
RHO_AIR = 1.2        # kg/m^3


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--preset", choices=PRESETS.keys())
    ap.add_argument("--server-kw", type=float, help="max power of one server (kW)")
    ap.add_argument("--servers-per-rack", type=int)
    ap.add_argument("--racks", type=int, default=1)
    ap.add_argument("--liquid-fraction", type=float, help="share of heat captured by liquid (0-1)")
    ap.add_argument("--utilization", type=float, default=0.8, help="average draw vs max (0-1)")
    ap.add_argument("--pue", type=float, default=1.3)
    ap.add_argument("--price-kwh", type=float, default=0.15, help="energy price per kWh (your currency)")
    ap.add_argument("--water-dt", type=float, default=10.0, help="liquid loop temperature rise (K)")
    ap.add_argument("--air-dt", type=float, default=12.0, help="air temperature rise across servers (K)")
    a = ap.parse_args()

    if a.preset:
        skw, spr, lf, note = PRESETS[a.preset]
        print(f"Preset {a.preset}: {note}")
    else:
        skw, spr, lf = 10.0, 4, 0.0
    skw = a.server_kw if a.server_kw is not None else skw
    spr = a.servers_per_rack if a.servers_per_rack is not None else spr
    lf = a.liquid_fraction if a.liquid_fraction is not None else lf

    rack_kw = skw * spr
    it_kw_max = rack_kw * a.racks
    it_kw_avg = it_kw_max * a.utilization
    fac_kw = it_kw_max * a.pue
    overhead_kw = fac_kw - it_kw_max
    annual_mwh = it_kw_avg * a.pue * 8760 / 1000

    liquid_kw = rack_kw * lf
    air_kw = rack_kw * (1 - lf)
    water_lpm = liquid_kw / (CP_WATER * RHO_WATER * a.water_dt) * 60 if liquid_kw else 0
    air_m3s = air_kw / (CP_AIR * RHO_AIR * a.air_dt) if air_kw else 0
    air_cfm = air_m3s * 2118.88

    line = "-" * 64
    print(line)
    print(f"Per server          : {skw:8.1f} kW")
    print(f"Per rack            : {rack_kw:8.1f} kW   ({spr} servers)")
    print(f"IT load (max)       : {it_kw_max:8.0f} kW = {it_kw_max/1000:.2f} MW   ({a.racks} racks)")
    print(f"Facility (PUE {a.pue:.2f}) : {fac_kw:8.0f} kW = {fac_kw/1000:.2f} MW   (cooling/power losses: {overhead_kw:.0f} kW)")
    print(f"Annual energy       : {annual_mwh:8.0f} MWh at {a.utilization:.0%} avg utilization")
    print(f"Annual energy cost  : {annual_mwh*1000*a.price_kwh:12,.0f} at {a.price_kwh}/kWh")
    print(line)
    print(f"Heat per rack       : {rack_kw:.1f} kW = {rack_kw*3412:,.0f} BTU/h = {rack_kw/3.517:.1f} tons of cooling")
    print(f"  to liquid ({lf:.0%})   : {liquid_kw:6.1f} kW -> {water_lpm:6.1f} L/min at dT={a.water_dt:.0f} K "
          f"({60/(CP_WATER*a.water_dt):.2f} L/min per kW)")
    print(f"  to air ({1-lf:.0%})      : {air_kw:6.1f} kW -> {air_m3s:5.2f} m^3/s = {air_cfm:,.0f} CFM at dT={a.air_dt:.0f} K")
    print(line)
    if rack_kw > 40 and lf < 0.5:
        print("WARNING: >40 kW per rack on mostly air is beyond what typical air-cooled halls handle. This is why")
        print("         AI factories move to direct-to-chip liquid cooling (and rear-door heat exchangers as a bridge).")
    print("Try: change --pue 1.5 -> 1.1, or --water-dt 10 -> 5, and see what moves.")


if __name__ == "__main__":
    main()
