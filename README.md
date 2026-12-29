# 16-bit single-cycle RISC processor

[![RTL verification](https://github.com/markandjoshi726/16-bit-risc-processor/actions/workflows/verification.yml/badge.svg?branch=main)](https://github.com/markandjoshi726/16-bit-risc-processor/actions/workflows/verification.yml)

This Verilog processor executes 16-bit instructions with eight writable registers and separate instruction and data memories. The verification suite checks a complete six-instruction program and 21 directed cases across all 16 opcode values.

[Simulation trace](Codes/simulation.txt) · [Directed testbench](Codes/tb_isa.sv) · [Datapath RTL](Codes/Datapath_Unit.v) · [Decoder](Codes/Control_Unit.v)

[Quartus RTL views, ModelSim waveforms and synthesis results](docs/evidence.md)

![Original Quartus RTL view showing the datapath and controller](docs/figures/top.png)

The original top level had only a clock input. The reviewed implementation exposes the program counter, instruction and pending register write so synthesis retains observable logic.

## Run both simulations

Use Verilator 5.032 with timing support, GNU Make and a C++ compiler to reproduce the passing Debian 13 CI run. The default Ubuntu 24.04 package failed the first instruction fetch assertion in the directed testbench. Run from the repository root.

```sh
cd Codes
make test
```

The Makefile runs lint, the program smoke test and the instruction checks. Run `make smoke` or `make isa` separately to isolate a failure. The [saved output](Codes/simulation.txt) comes from a desktop simulation. It excludes build logs and simulator timing statistics.

## Check synthesis

Run `make synth` from `Codes` with Yosys installed. For YoWASP use `make synth YOSYS=yowasp-yosys`. The target checks the flattened design and fails if no flip-flops remain. [Generic synthesis results](docs/evidence.md#revised-processor) are separate from the original Cyclone IV reports.

## Datapath

```mermaid
flowchart TD
    PC["Program counter"] --> ROM["Instruction memory"]
    ROM --> CU["Opcode decoder"]
    ROM --> RF["8 × 16-bit register file"]
    ROM --> IMM["Sign-extended immediate"]
    RF -->|First operand| ALU["16-bit ALU"]
    RF --> MUX["Operand select"]
    IMM --> MUX
    CU -.-> MUX
    MUX --> ALU
    ALU -->|Address| RAM["8 × 16-bit data memory"]
    RF -->|Store data| RAM
    ALU --> WB["Writeback select"]
    RAM --> WB
    WB --> RF
    ALU -->|Zero flag| NEXT["Next PC select"]
    CU -.-> NEXT
    ROM -->|Target bits| NEXT
    PC -->|PC + 2| NEXT
    NEXT --> PC
```

### Example program

The [program](Codes/test.prog) loads 1 into R0 and R1, adds them into R2, stores 2 at data word 1, reloads it into R0 and jumps to byte address 6. The [smoke test](Codes/tb_smoke.v) seeds that word with `0xBEEF` because the default data file already contains 2 there. This makes a skipped store observable. After six clocks it checks R0, R1, R2, memory and the jump target.

## Instruction set

The high four bits select the opcode. Bits 11:9 and 8:6 select the register operands. Bits 5:3 select the destination for register operations. Loads and ADDI write the register selected by bits 8:6. R0 is writable.

| Hex opcode | Operation | Behaviour |
|---|---|---|
| 0, 1 | LW, SW | Use the low three bits of base plus signed offset as the data word index |
| 2, 3 | ADD, SUB | Compute the low 16 bits of the sum or difference |
| 4 | NOT | Invert the first operand |
| 5, 6 | SLL, SRL | Shift logically by the second operand |
| 7, 8, 9 | AND, OR, SLT | Bitwise operations and unsigned less-than |
| B, C | BEQ, BNE | If taken, add twice the signed six-bit offset to PC + 2 |
| D | J | Combine the high three bits of PC + 2 with the 12-bit target and a low zero bit |
| E | ADDI | Add a sign-extended six-bit immediate |
| A, F | Reserved | Advance PC without writing registers or memory |

## What the tests establish

The [directed testbench](Codes/tb_isa.sv) injects each instruction into the current ROM slot. After each clock it checks the next PC and all eight registers and eight data words against expected state. It also checks the write enables and internal addition carry. The processor does not expose a software-visible carry register.

The review branch corrects ADDI decoding, drives the previously unconnected ALU carry output and disables unintended writes for reserved opcodes. The two-state Verilator runs cover selected cases. They do not prove exhaustive correctness, four-state behaviour or FPGA timing. The ROM has 15 words and uses PC bits 4:1. Index 15 is outside its defined range.

## Project history

Markand Joshi and Pankti Hedau, Electronics and Communication Engineering, Nirma University. The coursework builds on the FPGA4Student example credited in the [RTL](Codes/Risc_16_bit.v). The modular source files listed in the [Makefile](Codes/Makefile) are the tested implementation. The older combined file `test_Risc_16_bit.v` duplicates modules and predates these fixes. Exclude it from this build.
