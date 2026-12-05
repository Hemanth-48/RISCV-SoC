# Cadence Innovus PnR Project (`pipe_cpu` — `124ec0022_proj`)

Full **RTL-to-GDSII** Place-and-Route database, timing/area/power/DRC reports, final GDSII/DEF/SDF deliverables, and layout screenshots generated with **Cadence Innovus 21.15-s110_1**.

---

## Summary Metrics (`pipe_cpu`)

- **Design Status:** `Routed` (`synthesis/reports/10_summary.rpt`)
- **Standard Cell Count:** `14,541` instances (`0` hard macros)
- **Post-Route Timing (`pipe_cpu_postRoute.summary.gz` @ 10.0 ns SDC):**
  - **All Paths WNS:** `+1.188 ns`
  - **Reg-to-Reg WNS:** `+2.361 ns`

---

## Directory Layout

| Path | Contents |
|---|---|
| `foundary/` | Standard cell libraries (`fast_vdd1v0_basicCells.lib`, `slow_vdd1v0_basicCells.lib`) and LEF (`gsclib045_macro.lef`) |
| `proj/` | Synthesis netlist, constraints, and `top.mtarpt` |
| `synthesis/run_pnr.tcl`, `mmmc.tcl` | Innovus PnR and Multi-Mode Multi-Corner setup scripts |
| `synthesis/db/` | Saved checkpoints (`01_floorplan` through `06_final`) |
| `synthesis/outputs/` | Final `pipe_cpu_pnr.gds`, `pipe_cpu_pnr.def`, `pipe_cpu_pnr.sdf`, and post-PnR Verilog `pipe_cpu_pnr.v` |
| `synthesis/reports/` | Placement, CTS skew, DRC, connectivity, antenna, area, power, and setup/hold reports (`01`–`10`) |
| `synthesis/timingReports/` | Pre-CTS, Post-CTS, and Post-Route `.summary.gz` / `.tarpt.gz` timing signoff reports |
| `synthesis/screenshots/` | Visual captures for every PnR milestone |

---

## Layout Progression

| Floorplan | Power Plan | Placement (Physical) |
|---|---|---|
| ![Floorplan](synthesis/screenshots/01_floorplan.png) | ![Power Plan](synthesis/screenshots/02_powerplan.png) | ![Placement](synthesis/screenshots/03_placement_physical.png) |

| Placement (Amoeba) | Clock Tree Synthesis (CTS) | Final Routed Chip |
|---|---|---|
| ![Amoeba](synthesis/screenshots/03_placement_amoeba.png) | ![CTS](synthesis/screenshots/04_cts.png) | ![Routed](synthesis/screenshots/05_routed.png) |
