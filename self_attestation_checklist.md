# AMTGC Self-Attestation Checklist

Complete this checklist only after personally verifying each item.

- [ ] Repository follows the prescribed folder structure.
- [ ] All RTL modules compile without errors or unexplained warnings.
- [ ] All module instantiations use named port connections.
- [ ] Generic timer tests cover at least three parameter/target configurations.
- [ ] Zero-target and reset-during-count timer behavior are verified.
- [ ] Junction FSM sequence and non-zero all-red intervals are verified.
- [ ] Pedestrian request during yellow is retained and served exactly once.
- [ ] Shared arbiter fairness is demonstrated over more than 100 grants.
- [ ] Green-wave offset is measured and checked for at least five density combinations.
- [ ] Emergency override is checked during every traffic phase and pedestrian phase.
- [ ] Emergency release restarts from a defined safe state.
- [ ] Every 3-bit density value is tested; minimum and maximum limits are checked.
- [ ] Density changes during green follow the documented sample-and-hold policy.
- [ ] Reset is asserted during active integrated operation.
- [ ] Randomized/constrained-random test runs for a documented number of cycles.
- [ ] Final ModelSim transcript contains automatic PASS/FAIL summary.
- [ ] Required waveforms and screenshots are saved in `sim/waveforms/`.
- [ ] README commands were run successfully on the final source revision.
- [ ] Bug log reflects actual issues and fixes, not assumed issues.
- [ ] Public GitHub URL opens without login or permission request.
- [ ] Technical report and diagrams match the final RTL.
- [ ] Final RTL revision is identical to the revision that passed regression.

**Attestation:** I have reviewed the source, documentation, and evidence and have not represented unexecuted tests as passing.

Name: ____________________  
Date: ____________________  
Signature: ____________________
