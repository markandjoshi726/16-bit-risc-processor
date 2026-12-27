# 16-bit single-cycle RISC processor

This Nirma University coursework explores how instruction decoding, arithmetic, register writeback and memory access fit together in a Verilog processor. The RTL builds on the FPGA4Student example credited in the [source](Codes/Risc_16_bit.v).

## Trace an instruction

1. [Instruction memory](Codes/Instruction_Memory.v) selects a 16-bit word from [test.prog](Codes/test.prog) using PC bits 4 through 1.
2. [Control](Codes/Control_Unit.v) decodes the opcode. The [datapath](Codes/Datapath_Unit.v) routes register operands and immediate values to the [ALU](Codes/ALU.v).
3. [Data memory](Codes/Data_Memory.v) starts with [eight words](Codes/test.data). The datapath selects the value to write back and the next program counter.

## Run the fetch smoke test

With Icarus Verilog installed, run from the repository root. Stay in `Codes` for both commands so the simulator can locate the memory images.

```sh
cd Codes
iverilog -g2012 -s tb_smoke -o sim.out tb_smoke.v Risc_16_bit.v Datapath_Unit.v Control_Unit.v ALU.v alu_control.v GPRs.v Data_Memory.v Instruction_Memory.v
vvp sim.out
```

[The testbench](Codes/tb_smoke.v) checks the initial program counter, drives six cycles and stops on unknown PC or instruction bits. It does not check the result of every instruction. The legacy `test_Risc_16_bit.v` combines several modules in one file. Compiling it alongside the modular design causes duplicate definitions.

## Authors

- **Markand Joshi** , Electronics & Communication Department, Nirma University
- **Pankti Hedau** , Electronics & Communication Department, Nirma University
