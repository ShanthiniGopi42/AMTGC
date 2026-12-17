# AMTGC Workflow

1. Apply synchronous reset to initialize both controllers, timer instances, coordinator, and arbiter.
2. Junction A begins its master NS-green phase.
3. Junction A's NS-start pulse is passed to the green-wave coordinator.
4. The coordinator waits the configured number of clock cycles and pulses Junction B's NS-start enable.
5. Each junction advances through NS green, NS yellow, all-red, EW green, EW yellow, and all-red using its generic timer.
6. Pedestrian button events are latched as pending requests by the corresponding junction controller.
7. The shared round-robin arbiter grants one pending request at a time.
8. The controller services a granted pedestrian request at its designated safe insertion point.
9. Traffic density is sampled on entry to each green phase; the target is clamped to minimum and maximum limits.
10. Emergency override takes priority over normal sequencing and places both controllers in all-red.
11. When emergency override is released, the master restarts at NS green and the secondary waits for the next coordinated start pulse.
12. Testbenches check timer operation, sequencing, mutual exclusion, arbitration, coordination, emergency response, and adaptive timing.
