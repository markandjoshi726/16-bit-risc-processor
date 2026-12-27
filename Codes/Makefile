VERILATOR ?= verilator
RTL = Risc_16_bit.v Datapath_Unit.v Control_Unit.v ALU.v alu_control.v GPRs.v Data_Memory.v Instruction_Memory.v

.PHONY: test smoke isa lint
test: lint smoke isa
lint:
	$(VERILATOR) --lint-only --top-module Risc_16_bit $(RTL)
smoke: obj_dir/smoke/Vtb_smoke
	./$<
isa: obj_dir/isa/Vtb_isa
	./$<
obj_dir/smoke/Vtb_smoke: tb_smoke.v $(RTL) Parameter.v Makefile
	mkdir -p $(@D)
	$(VERILATOR) --binary --timing -j 2 --top-module tb_smoke --Mdir obj_dir/smoke tb_smoke.v $(RTL)
obj_dir/isa/Vtb_isa: tb_isa.sv $(RTL) Parameter.v Makefile
	mkdir -p $(@D)
	$(VERILATOR) --binary --timing -j 2 --top-module tb_isa --Mdir obj_dir/isa tb_isa.sv $(RTL)

YOSYS ?= yosys
.PHONY: synth
synth:
	$(YOSYS) -p 'read_verilog $(RTL); synth -top Risc_16_bit -flatten; check -assert; select -assert-any t:*DFF*; stat'
