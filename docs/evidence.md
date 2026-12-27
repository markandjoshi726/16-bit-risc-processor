# Processor design and verification

[Back to the project](../README.md) · [Simulation log](../Codes/simulation.txt) · [Synthesis log excerpt](synthesis.txt)

## Revised processor

The original clock-only top level had no output ports. Quartus warning 15610 stated that no output depended on the clock. In a separate Yosys run the clock-only version retained only seven scope metadata entries. Exposing internal state at the module boundary lets the synthesiser preserve logic that drives those outputs.

| Output | Width | Interpretation immediately before a rising edge |
|---|---:|---|
| `trace_pc` | 16 | Current byte address |
| `trace_instr` | 16 | Word at the current address |
| `trace_write_en` | 1 | Whether the register file will be written |
| `trace_write_data` | 16 | Pending value, meaningful when write enable is high |

Yosys 0.72 reported **207 flip-flops** in the generic netlist, comprising 192 enabled, 10 plain and 5 synchronously reset flip-flops. The check pass reported zero problems. These counts depend on the bundled memory images and the tool version. They cannot be translated directly into Cyclone IV logic elements.

The [program test](../Codes/tb_smoke.v) checks the observable PC and fetch outputs. The [instruction tests](../Codes/tb_isa.sv) check write enable and writeback data against the expected result as well as internal state. Both simulations passed after the output changes.

## Original Quartus results

The following rows come from separate Quartus II 13.1 fitter summaries for the 2024 coursework. The builds use two Cyclone IV GX devices. The datapath contains other modules in the table, so adding the rows would double-count hardware.

| Standalone top level | Device | Logic elements | Registers | Pins |
|---|---|---:|---:|---:|
| Datapath_Unit | EP4CGX15BF14C6 | 579 | 196 | 16 |
| Control_Unit | EP4CGX15BF14C6 | 9 | 0 | 15 |
| Instruction_Memory | EP4CGX15BF14C6 | 9 | 0 | 32 |
| alu_control | EP4CGX15BF14C6 | 6 | 0 | 9 |
| ALU | EP4CGX22CF19C6 | 277 | 0 | 52 |
| GPRs | EP4CGX22CF19C6 | 168 | 128 | 59 |
| Data_Memory | EP4CGX22CF19C6 | 154 | 128 | 51 |
| Risc_16_bit | EP4CGX15BF14C6 | 0 | 0 | 1 |
| test_Risc_16_bit | EP4CGX15BF14C6 | 0 | 0 | 1 |

The successful fitter status for the last two rows does not establish a working CPU on a board. The archived programming files also do not demonstrate board operation. No measured operating frequency or physical FPGA result is claimed.

## Original RTL views

The figures below come from the report by Pankti Hedau and Markand Joshi, Nirma University. They show the original design before the decoder corrections and additional trace ports.

![Clock-only top level from page 2](figures/top.png)

| Datapath, page 4 | Control logic, page 5 |
|---|---|
| ![Quartus datapath](figures/datapath.png) | ![Quartus controller](figures/control.png) |

## Original ModelSim captures

These waveform panes come from page 6 of the report. They document the original simulation session. The current automated checks use Verilator and have their own [expected results](../Codes/tb_isa.sv).

### Data transfer
![Data transfer simulation](figures/transfer.png)

### Arithmetic
![Arithmetic simulation](figures/arithmetic.png)

### Logic
![Logical operations](figures/logic.png)

### Branching
![Branch operations](figures/branch.png)

### Control signals
![Control signals and program counter](figures/control-signals.png)
