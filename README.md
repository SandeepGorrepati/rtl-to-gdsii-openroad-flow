# Sky130 HD RTL-to-GDSII flow for a 32-bit ALU

![Verification](https://github.com/SandeepGorrepati/rtl-to-gdsii-openroad-flow/actions/workflows/verify.yml/badge.svg)

The 32-bit combinational ALU was synthesized, placed, routed, extracted and streamed to GDSII in a local OpenROAD run. [Physical implementation evidence and reproduction](physical/README.md) covers constraints, layout readback, verification and limitations. The GitHub workflow covers functional simulation, generic synthesis and equivalence only.

## Design

Opcodes select addition/subtraction modulo 2^32, bitwise AND/OR/XOR, one-bit logical left/right shifts, and default zero. The shift amount is fixed at one; this is not a variable barrel shifter.

## Evidence

| Stage | Observed result |
|---|---|
| Python arithmetic oracle versus RTL | 8,200 vectors passed across all eight opcode values |
| Fresh Yosys synthesis | Generic logic netlist generated in CI |
| Same independent oracle versus synthesized netlist | 8,200 vectors passed |
| Yosys combinational equivalence | All 32 output-bit equivalence cells proven; zero unproven |

Vectors include a cross-product of boundary values and 1,000 deterministic random operand pairs, each exercised under every opcode. Python integer arithmetic supplies the expected data; neither the RTL nor the gate netlist computes its own test expectation. Formal equivalence covers the combinational input space relative to the RTL specification; it does not prove that the RTL matches an external ISA specification.

## Reproduce

The synth pass already runs ABC. A second abc -fast pass failed on Yosys 0.71+230. With that redundant pass removed, both simulations passed 8,200 vectors each and all 32 output bits proved equivalent.

Install Python 3, Icarus Verilog, and Yosys. From the root:

```bash
python3 scripts/gen_vectors.py
iverilog -g2012 -s tb_oracle -o build/rtl rtl/alu.v rtl/tb_oracle.v
vvp build/rtl
mkdir -p reports
yosys -s scripts/synth.ys
iverilog -g2012 -s tb_oracle -o build/gate reports/alu_netlist.v rtl/tb_oracle.v
vvp build/gate
yosys -s scripts/equiv.ys
```

CI saves fresh synthesis/equivalence logs and the generated netlist as artifacts. A scoreboard mismatch, timeout, synthesis error, or unproven equivalence fails the workflow. The older checked-in netlist/report are historical outputs; use a fresh run's artifacts for current tool-dependent cell statistics.
## Related work

The [registered ALU timing exercise](https://github.com/SandeepGorrepati/synth-sta) uses a separate 8-bit design. Its 2 ns timing experiment is independent of this combinational ALU's 10 ns virtual I/O constraint. [Previous synthesis validation](proof/UPGRADE_VALIDATION.md) records the earlier project stage.
