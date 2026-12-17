Adaptive Multi-Junction Traffic Grid Controller (AMTGC)
VLSI Internship Project — ElevanceSkills
Author: Shanthini G.
RTL: Verilog HDL
Simulation Tool: ModelSim
1. Project Overview
The Adaptive Multi-Junction Traffic Grid Controller (AMTGC) is a coordinated digital traffic-control system designed for two four-way road junctions, Junction A and Junction B. The system uses reusable, parameterized Verilog modules to manage traffic signal sequencing, pedestrian requests, emergency conditions, and traffic-density-based green timing.

The design integrates the following features:
- Moore finite-state-machine (FSM) traffic sequencing for Junction A and Junction B.
- A reusable parameterized generic timer for traffic-phase timing.
- A shared round-robin pedestrian request arbiter.
- Green-wave coordination between the two junctions, with a configurable delay before Junction B begins its North–South green phase.
- A system-wide emergency override that places both junctions in an all-red state.
- Traffic-density-based adaptive green-time calculation with minimum and maximum timing limits.
- A hierarchical and modular RTL architecture using named port connections.
2. Repository Structure
AMTGC/
├── rtl/
│   ├── amtgc_top.v
│   ├── junction_controller.v
│   ├── generic_timer.v
│   ├── ped_arbiter.v
│   └── green_wave_coordinator.v
├── tb/
│   ├── tb_generic_timer.v
│   ├── tb_junction_controller.v
│   └── tb_amtgc_top.v
├── docs/
│   ├── technical_report.docx
│   ├── architecture_diagram.png
│   ├── workflow_diagram.png
│   ├── fsm_junction_controller.png
│   ├── assumptions.md
│   ├── bug_log.md
│   └── self_attestation_checklist.md
├── sim/
│   ├── logs/
│   └── waveforms/
└── README.md
3. System Architecture
The top-level module, amtgc_top, integrates the two junction controllers, pedestrian arbiter, and green-wave coordinator.
- Junction A operates as the master junction.
- Junction B operates as the coordinated secondary junction.
- Each junction uses the reusable junction_controller module and its own generic_timer instance.
- The ped_arbiter receives pedestrian requests from both junctions and issues grants using a rotating round-robin preference.
- The green_wave_coordinator generates a delayed start pulse for Junction B based on Junction A's North–South start event.
- The emergency override is distributed to both junction controllers.
All sequential modules operate from a common clock and use an active-low synchronous reset.
4. Traffic Signal Operation
Each junction supports the following normal traffic sequence:
1. North–South Green
2. North–South Yellow
3. All-Red clearance interval
4. East–West Green
5. East–West Yellow
6. All-Red clearance interval
A non-zero all-red interval separates conflicting traffic directions. The pedestrian phase is scheduled at a safe point in the sequence when a pedestrian request has been granted.
5. Clock, Reset, and Timing Configuration
- Clock: One common rising-edge clock domain.
- Reset: Active-low synchronous reset, rst_n.
- Emergency override: Synchronous system-wide input. When asserted, both junction controllers enter their all-red emergency state and remain there while the override is active.
- Green-wave delay: Configurable through GREEN_WAVE_DELAY; the default configuration is five clock cycles.
- Timer: Configurable through COUNTER_WIDTH and the runtime count_target input.
- Zero timer target: A zero target asserts done on the first active clock edge when start is asserted.
- Adaptive timing: Traffic density is sampled when a green phase begins. The resulting green-time target is held for that phase and is bounded by the configured minimum and maximum values.
- All-red interval: RED_TIME is configured as a non-zero interval to provide clearance between conflicting directions.
6. Module Description
Module	Description
amtgc_top.v	Integrates both junctions, pedestrian arbitration, green-wave coordination, reset, and emergency override.
junction_controller.v	Implements the Moore FSM, traffic-light outputs, pedestrian request handling, and adaptive green-time target calculation.
generic_timer.v	Provides reusable parameterized timing functionality using a counter and configurable target value.
ped_arbiter.v	Handles pedestrian requests from both junctions using rotating arbitration preference.
green_wave_coordinator.v	Generates the delayed start event used to coordinate Junction B with Junction A.
7. Simulation and Verification
The project includes separate testbenches for the generic timer, individual junction controller, and integrated AMTGC system.
Testbench Files
- tb/tb_generic_timer.v — checks timer counting, target completion, reset behavior, and zero-target behavior.
- tb/tb_junction_controller.v — observes junction-controller sequencing and checks basic traffic-signal safety.
- tb/tb_amtgc_top.v — exercises the integrated system, pedestrian requests, emergency override, and basic signal behavior.
ModelSim Compilation Commands
Run the following commands from the repository root:
vlib work
vlog rtl/generic_timer.v
vlog rtl/ped_arbiter.v
vlog rtl/green_wave_coordinator.v
vlog rtl/junction_controller.v
vlog rtl/amtgc_top.v
vlog tb/tb_generic_timer.v
vlog tb/tb_junction_controller.v
vlog tb/tb_amtgc_top.v
Run the Testbenches
vsim -c work.tb_generic_timer -do "run -all; quit -f"
vsim -c work.tb_junction_controller -do "run -all; quit -f"
vsim -c work.tb_amtgc_top -do "run -all; quit -f"
View Integrated Simulation Waveforms
vsim work.tb_amtgc_top
add wave -r /*
run -all
Simulation logs and waveform evidence are organized under sim/logs/ and sim/waveforms/.
8. Design Documentation
The docs/ directory contains the technical and design documentation for the project:
- technical_report.docx — detailed technical report covering the project overview, architecture, RTL design, FSM design, verification methodology, simulation results, engineering challenges, and conclusions.
- architecture_diagram.png — top-level module architecture and interconnections.
- workflow_diagram.png — system operation and control workflow.
- fsm_junction_controller.png — traffic-controller FSM sequence.
- assumptions.md — clocking, reset, timing, arbitration, and adaptive-control assumptions.
- bug_log.md — project issue and resolution record.
- self_attestation_checklist.md — project review and submission checklist.
9. Conclusion
The AMTGC project brings together parameterized RTL design, finite-state-machine control, reusable timing logic, pedestrian arbitration, coordinated traffic sequencing, emergency handling, and adaptive green-time control in a modular Verilog architecture.

The hierarchical design supports independent module development and system-level integration. The included testbenches and ModelSim workflow provide the simulation framework for evaluating the timer, junction controllers, and co
