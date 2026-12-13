# Week 1: Parameterized ALU with Self-Checking Testbench

A 32-bit (parameterized) ALU written in SystemVerilog, supporting the integer operations needed for an RV32I RISC-V core. This block is reused later in the CPU datapath.

## Operations

| alu_op | Name | Operation |
|---|---|---|
| 0 | ADD | a + b |
| 1 | SUB | a - b |
| 2 | AND | a & b |
| 3 | OR | a \| b |
| 4 | XOR | a ^ b |
| 5 | SLL | shift left logical by b[4:0] |
| 6 | SRL | shift right logical by b[4:0] |
| 7 | SRA | shift right arithmetic by b[4:0] |
| 8 | SLT | 1 if a < b (signed), else 0 |
| 9 | SLTU | 1 if a < b (unsigned), else 0 |

Any other `alu_op` returns 0. The `zero` output is high when `result == 0` (used for branches later).

## Files

- `alu.sv` - the ALU (`WIDTH` parameter, default 32)
- `alu_tb.sv` - self-checking testbench
- `alu_waveform.png` - waveform from the simulation

## Verification

- **Directed tests:** 13 cases with hand-computed expected values (overflow wrap, negative results, SRL vs SRA, SLT vs SLTU, undefined opcode, zero flag).
- **Random tests:** 1000 random input pairs for each of the 10 operations, checked against a reference function.
- **Result:** 10013 tests, 0 errors.
- **Bug check:** the testbench was confirmed to fail when a deliberate bug was introduced in the ALU (SUB changed to ADD).

## How to run

Requires Icarus Verilog and GTKWave.

```
iverilog -g2012 -o alu_sim alu.sv alu_tb.sv
vvp alu_sim
gtkwave alu.vcd
```

Expected output:

```
Tests run: 10013   Errors: 0
RESULT: PASS
```

## Waveform

![ALU waveform](alu_waveform.png)

## Tools

SystemVerilog, Icarus Verilog 12, GTKWave, Git (WSL2 Ubuntu).
