# Traffic Light Controller: RTL to GDSII

A traffic light controller for a two-road intersection, designed in SystemVerilog and taken through the full open-source digital design flow on the SkyWater 130 nm process: simulation, synthesis, timing and power analysis, place and route, and signoff checks.

## Specification

Two roads (main and side), each with red, yellow and green lights. Four states repeat in order:

| State | Code | Main road | Side road | Duration |
|---|---|---|---|---|
| S0 | 00 | Green | Red | 10 ticks |
| S1 | 10 | Yellow | Red | 2 ticks |
| S2 | 01 | Red | Green | 10 ticks |
| S3 | 11 | Red | Yellow | 2 ticks |

One tick is one clock cycle, so a full cycle is 24 ticks. The two roads are never green together, and every green passes through yellow before red.

## Architecture

- **FSM (Moore, 4 states):** moves to the next state when `done` is high, drives the six lights from the current state, and sets `clear = done`.
- **Counter (4 bits):** counts clock cycles and returns to 0 on reset or `clear`.
- **Done logic (in `top`):** `done` is high when the counter reaches 9 in a green state or 1 in a yellow state.

The counter value feeds the done logic, `done` makes the FSM change state, and `clear` restarts the counter on the same clock edge.

![State diagram](images/state_diagram.png)

## Repository layout

```
rtl/        counter.sv, fsm.sv, top.sv
tb/         top_tb.sv (testbench)
synth/      netlist.v (Yosys netlist mapped to sky130_fd_sc_hd)
openlane/   config.json
results/    results.txt, top.gds, signoff and synthesis reports
images/     waveform and layout screenshots
```

## Results

### Simulation

Main green, main yellow, side green and side yellow last 10, 2, 10 and 2 cycles. `done` and `clear` pulse together for one cycle at each state change, and the counter returns to 0 on the same edge the lights change. The first main green is 11 cycles because the reset cycles are included.

![Waveform](images/waveform.png)

### Pre-layout (Yosys and OpenSTA, binary state encoding)

| Metric | Value |
|---|---|
| Cells | 29 (6 flip-flops) |
| Area | 255.24 um^2 |
| Setup slack at 10 ns | +7.45 ns |
| Minimum period / f_max | 2.55 ns / about 392 MHz |
| Hold slack | +0.46 ns |
| Power at 100 MHz | 27.7 uW |

### Layout (OpenLane 1, sky130_fd_sc_hd, typical corner)

| Metric | Value |
|---|---|
| Die | 100 x 100 um (set by hand) |
| Logic cells after synthesis | 43 (8 flip-flops), 450.43 um^2 |
| Setup slack at 10 ns (after parasitic extraction) | +6.26 ns |
| Hold slack | +0.35 ns |
| Estimated f_max | about 267 MHz (estimate from slack, not re-run at a faster clock) |
| Power at 100 MHz | 112 uW |
| Signoff | Magic DRC 0, routing 0, antenna 0, LVS errors 0, XOR differences 0 |

The final layout is `results/top.gds`.

![Full layout](images/layout_full.png)
![Zoomed layout](images/layout_zoom.png)

## Notes and limitations

- The pre-layout and layout numbers come from **different netlists**. The pre-layout run used a manual Yosys flow with binary encoding (6 flip-flops). OpenLane uses its own synthesis script and produced 8 flip-flops, which suggests the FSM was recoded to one-hot (not confirmed from the synthesis log). Do not compare the two columns as one design.
- Pre-layout timing has no wire delay and an ideal clock, and power uses default switching activity, so both are estimates.
- Power rose from 27.7 uW to 112 uW after layout. The likely cause is the clock tree and repair cells that the layout adds, but I did not confirm this from a per-cell report.
- The KLayout DRC and CVC checks did not run (the metrics show -1), so DRC evidence is from Magic only.
- Only register-to-register paths are constrained. No input or output delays were set.

## How to reproduce

**Simulation:** run `tb/top_tb.sv` with the three files in `rtl/` in any SystemVerilog simulator.

**Synthesis (Yosys):**

```
read_verilog -sv counter.sv fsm.sv top.sv
hierarchy -top top
proc
opt
techmap
opt
dfflibmap -liberty <sky130_fd_sc_hd__tt_025C_1v80.lib>
abc -liberty <sky130_fd_sc_hd__tt_025C_1v80.lib>
opt
stat -liberty <sky130_fd_sc_hd__tt_025C_1v80.lib>
write_verilog -noattr netlist.v
```

**Layout (OpenLane 1):** put the files from `rtl/` in `designs/traffic_light/src/`, copy `openlane/config.json` to `designs/traffic_light/`, and run:

```
./flow.tcl -design traffic_light -tag run1
```

## Tools

Vivado simulator, Yosys, OpenSTA, OpenLane 1 (OpenROAD, Magic, Netgen), KLayout, sky130 PDK.
