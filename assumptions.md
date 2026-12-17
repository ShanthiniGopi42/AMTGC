# AMTGC Assumptions and Design Contract

1. **Clock domain:** Every sequential module uses the same rising-edge `clk`.
2. **Reset:** `rst_n` is an active-low synchronous reset.
3. **Emergency:** `emergency_override` is sampled synchronously. When high, each controller selects its all-red emergency state on the next rising edge. It remains all-red while high.
4. **Timer semantics:** The timer counts while `start=1`. A non-zero target N completes after N active clock edges under the implemented counter convention. A zero target completes on the first active edge.
5. **All-red clearance:** `RED_TIME` must be greater than zero in a safety-qualified configuration.
6. **Green-wave:** Junction A is the master. Junction B receives a delayed start pulse. The default delay parameter is five clock cycles. The exact measured offset must be recorded from simulation.
7. **Adaptive timing:** A 3-bit density value is sampled when a green phase is entered. The target is base green time plus density times `DENSITY_STEP`, clamped to `MIN_GREEN_TIME` and `MAX_GREEN_TIME`.
8. **Pedestrian requests:** A button event sets a pending request. The controller keeps its request asserted until the arbiter grant is received.
9. **Arbitration:** The arbiter uses a rotating preference when both requests are asserted. It issues a one-cycle grant pulse.
10. **Simulation scope:** RTL simulation does not establish real-world sensor performance, road safety certification, or physical deployment readiness.
11. **Portability:** The project uses Verilog-2001 constructs. Confirm simulator support and compile all source files in the documented order.
12. **Implementation review:** The final delivered source must be reviewed against these assumptions. If any source behavior differs, update this document and rerun verification.
