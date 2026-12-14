# Sky130 HD physical implementation

A local Ubuntu 22.04 WSL run on 14 December 2026 produced a routed GDSII layout from the existing 32-bit ALU at 3c30c2f. The RTL stayed unchanged. Setup, scripts, investigation and verification were AI-assisted. GitHub Actions exercises the generic logic flow only.

![OpenROAD routed design before stream-out](../proof/sky130/routed.png)

## Reproduce

Use OpenROAD-flow-scripts at 62c47396f05a3b6627cf6747efe577f3ec53c662, including its sky130hd platform files. The local checkout f25cf729a differs only in its root README. Put OpenROAD 26Q2-1164-g08f67ee5ec, Yosys 0.71+230 (f144d5186), KLayout 0.30.7 and Python 3 with PyYAML on PATH. Use a fresh output directory without spaces.

```bash
export ORFS_FLOW="$HOME/OpenROAD-flow-scripts/flow"
export WORK_HOME="$(mktemp -d)"
physical/run.sh all
physical/finish.sh
echo "$WORK_HOME/results/sky130hd/alu/base/alu.gds"
```

The first command runs synthesis, floorplanning, power distribution, placement, timing repair, global and detailed routing, filler insertion, RC extraction, timing analysis and GDS merge. There are no sequential elements or physical clock sinks. The CTS stage performs timing repair without building a clock tree.

The second command builds the reference CDL and produces **alu.gds** alongside the raw **6_final.gds**. It reads the layout back, verifies the logical netlists, runs DRC and compares extracted devices and connectivity to the CDL. Use a fresh run when changing the configuration. A new GDS export may have a different timestamp and hash.

## Clean-run measurements

| Check | Result |
|---|---|
| Top and boundary | alu, 112.96 × 112.96 µm, 66 hierarchy cells, 6,617 direct instances including physical cells |
| Standard-cell area | 5,222.51 µm², 43.48% core utilization |
| Detailed route | 11,200 µm reported wire length, zero final router violations, zero reported antenna violations |
| OpenRCX | 778 nets extracted, SPEF written |
| Reported max / min path slack | +0.611 / +2.649 ns, zero negative slack total for each |
| Yosys SAT | Pre/post resize and source RTL versus final logical netlist both equivalent |
| KLayout | Zero markers in bundled Sky130 HD DRC deck. Adapted LVS comparison matched, including 101 named terminal nets |

Timing uses Sky130 HD TT 25 °C, 1.80 V, a 10 ns virtual clock and 1 ns input and output delays. The SPEF comes from the routed OpenROAD database before GDS pin materialization. There is no GDS re-extraction for STA, external load characterization, multi-corner closure or measured clock frequency. The router warned about unsupported LEF58 enclosure entries. The setup slack estimate after global routing was negative before final extraction. Reported timing refers only to the final extracted model.

## Verification details

- ORFS requested a Kepler executable that was absent. The configuration hook calls a Yosys adapter instead. It loads Liberty functions, flattens the two combinational designs and proves the output mismatch trigger stays low. Internal node names are not assumed equivalent across cell resizing and pin swaps. Replacing addition with subtraction in a temporary RTL copy produced a counterexample.
- The original stream mapped DEF pins to datatype 16. Of 99 signal labels, 74 lacked drawing metal beneath their centers. The conversion copies the 99 top-level pin rectangles to datatype 20 on the same metals. It leaves the original stream untouched. The final comparison checks the 99 signal names and both supplies. Swapping two input labels passed topology comparison but failed the named-net check.
- The stock LVS invocation failed to parse CDL. A scratch copy translates slash separators and explicit short resistors to SPICE syntax. The adapted deck writes an LVS database, simplifies both networks and includes physical P taps in the substrate. The tap cell lacks the 236/0 marker used for substrate elsewhere. This change uses tap geometry, without forcing VSS and VNB equal by name. No device tolerances were loosened. The DRC deck is unchanged.
- These are educational project checks. The adapted LVS deck and the supplied DRC subset do not establish foundry signoff, manufacturing readiness or production timing closure.

[Run extracts](../proof/sky130/results.txt) and [timing report](../proof/sky130/timing.rpt) document the selected run. Generated layouts and raw transcripts are retained locally.
