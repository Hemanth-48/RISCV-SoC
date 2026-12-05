# 05 — Cadence ASIC Physical Design Flow (RTL-to-GDSII)

ASIC physical implementation (Floorplan, Power Planning, Placement, Clock Tree Synthesis, Routing, and Timing Signoff) for **`pipe_cpu`** using **Cadence Innovus 21.15**.

---

## Subfolder

| Folder | Design | Standard Cells | Target Clock | Post-Route WNS |
|---|---|---:|---:|---:|
| [`124ec0022_proj/`](./124ec0022_proj/README.md) | `pipe_cpu` | **14,541** | 100 MHz (`10.0 ns`) | **+1.188 ns** (`+2.361 ns` reg2reg) |

---

## Physical Design Stages

| Floorplan | CTS | Final Routed |
|---|---|---|
| ![Floorplan](124ec0022_proj/synthesis/screenshots/01_floorplan.png) | ![CTS](124ec0022_proj/synthesis/screenshots/04_cts.png) | ![Routed](124ec0022_proj/synthesis/screenshots/05_routed.png) |
