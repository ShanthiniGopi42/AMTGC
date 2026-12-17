# Adaptive Multi-Junction Traffic Grid Controller (AMTGC)

VLSI internship project — ElevanceSkills  
Author: Shanthini G.  
RTL: Verilog HDL | Simulator: ModelSim

## 1. Overview
AMTGC models two coordinated four-way junctions. The design includes:
- Moore FSM traffic sequencing for Junction A and Junction B.
- A reusable parameterized generic timer.
- A shared round-robin pedestrian request arbiter.
- A delayed green-wave start pulse for Junction B.
- System-wide emergency override to all-red.
- Traffic-density-based green-time target calculation with minimum/maximum limits.

## 2. Repository layout
```text
AMTGC/
├── rtl/       # synthesizable RTL
├── tb/        # simulation testbenches
├── docs/      # report and project documentation
└── sim/       # logs and waveform evidence
```

## 3. Clock, reset, and timing assumptions
- One common rising-edge clock domain.
- Active-low synchronous reset `rst_n`.
- Emergency override is synchronous and takes effect on the first active clock edge on which it is sampled.
- The coordinator is parameterized by `GREEN_WAVE_DELAY` (default 5 clock cycles).
- Timer target zero produces `done` on the first active clock edge with `start=1`.
- Density is sampled into the green target when a green phase is entered; changing density mid-green affects the next green phase.
- The controller requires a non-zero `RED_TIME` for the all-red safety interval.

## 4. Module hierarchy
```text
amtgc_top
├── ped_arbiter
├── green_wave_coordinator
├── junction_controller (A, master)
│   └── generic_timer
└── junction_controller (B, slave)
    └── generic_timer
```

## 5. ModelSim commands
Run from the repository root. Adjust file paths only if your local simulator setup requires it.

```tcl
vlib work
vlog rtl/generic_timer.v
vlog rtl/ped_arbiter.v
vlog rtl/green_wave_coordinator.v
vlog rtl/junction_controller.v
vlog rtl/amtgc_top.v
vlog tb/tb_generic_timer.v
vlog tb/tb_junction_controller.v
vlog tb/tb_amtgc_top.v
vsim -c work.tb_generic_timer -do "run -all; quit -f"
vsim -c work.tb_junction_controller -do "run -all; quit -f"
vsim -c work.tb_amtgc_top -do "run -all; quit -f"
```

For waveform inspection:
```tcl
vsim work.tb_amtgc_top
add wave -r /*
run -all
```

## 6. Testbench scope and evidence status
The included testbenches are starter self-checking/directed benches. They do not, by themselves, constitute proof that every internship acceptance criterion has passed. In particular, extend `tb_amtgc_top.v` to run and check:
1. emergency assertion during every FSM phase and during pedestrian service;
2. more than 100 pedestrian grants with starvation/fairness scoreboarding;
3. green-wave edge offset measurement for at least five density pairs;
4. complete density sweep for all 3-bit values and min/max clamping;
5. reset during active operation and rapid emergency assertion/deassertion;
6. randomized or constrained-random traffic and pedestrian stimuli.

Do not mark these cases PASS until they have been run and their actual ModelSim transcript and waveforms have been saved in `sim/`.

## 7. Required additional documents
See `docs/assumptions.md`, `docs/bug_log.md`, and `docs/self_attestation_checklist.md`.
Add the final technical report and rendered diagrams to `docs/`.

## 8. Submission integrity
Before submitting, confirm that the exact RTL revision in GitHub is the revision used for the final passing regression. Make the repository public and test every URL in a signed-out/private browser session. The internship portal states that final submission is one-time and cannot be edited.
