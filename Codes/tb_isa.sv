`timescale 1ns/1ps
// Inject one instruction at the current ROM address, then check committed state.
module tb_isa;
  reg clk = 0;
  wire [15:0] pc_out, instruction_out, data_out;
  wire write_out;
  Risc_16_bit dut(.clk(clk), .trace_pc(pc_out), .trace_instr(instruction_out),
                  .trace_write_data(data_out), .trace_write_en(write_out));
  logic [15:0] regs[0:7], ram[0:7];
  integer count = 0;
  localparam integer NONE = -1;

  task automatic step(input string label_text, input logic [15:0] word,
                      input logic [15:0] next_pc, input integer rd,
                      input integer addr, input logic [15:0] expected,
                      input logic carry);
    logic [15:0] pc;
    begin
      pc = dut.DU.pc_current;
      if (pc[0] || pc > 28) $fatal(1, "Invalid fetch address %h", pc);
      dut.DU.im.memory[pc[4:1]] = word;
      #2;
      if (pc_out !== pc || instruction_out !== word) $fatal(1, "%s fetch", label_text);
      if (dut.DU.alu_unit.carry !== carry) $fatal(1, "%s carry", label_text);
      if (rd != NONE && data_out !== expected)
        $fatal(1, "%s writeback output", label_text);
      if (write_out !== (rd != NONE) || dut.mem_write !== (addr != NONE))
        $fatal(1, "%s unexpected write enable", label_text);
      if (rd != NONE) regs[rd] = expected;
      if (addr != NONE) ram[addr] = expected;
      clk = 1;
      #2;
      clk = 0;
      #1;
      if (dut.DU.pc_current !== next_pc)
        $fatal(1, "%s PC %h expected %h", label_text, dut.DU.pc_current, next_pc);
      for (int i=0; i<8; i++) begin
        if (dut.DU.reg_file.reg_array[i] !== regs[i])
          $fatal(1, "%s R%0d expected %h got %h", label_text, i, regs[i], dut.DU.reg_file.reg_array[i]);
        if (dut.DU.dm.memory[i] !== ram[i])
          $fatal(1, "%s RAM[%0d] expected %h got %h", label_text, i, ram[i], dut.DU.dm.memory[i]);
      end
      count++;
      $display("%02d  %04h  %04h  %04h  %s", count, pc, word, next_pc, label_text);
    end
  endtask

  initial begin
    #1;
    for (int i=0; i<8; i++) begin
      regs[i] = 0;
      ram[i] = dut.DU.dm.memory[i];
    end
    $display("ID  PC    WORD  NEXT  CHECK");
    //                       instruction       PC   Rd   RAM    value    carry
    step("ADDI R1=5",       16'he045,          2,   1,   NONE,  5,       0);
    step("ADDI R2=2",       16'he082,          4,   2,   NONE,  2,       0);
    step("ADD R3=5+2",      16'h2298,          6,   3,   NONE,  7,       0);
    step("SUB R3=5-2",      16'h3298,          8,   3,   NONE,  3,       0);
    step("NOT R3=~5",       16'h4218,         10,   3,   NONE,  16'hfffa,0);
    step("SLL R3=5<<2",     16'h5298,         12,   3,   NONE,  20,      0);
    step("SRL R3=5>>2",     16'h6298,         14,   3,   NONE,  1,       0);
    step("AND R3=5&2",      16'h7298,         16,   3,   NONE,  0,       0);
    step("OR R3=5|2",       16'h8298,         18,   3,   NONE,  7,       0);
    step("SLT R4=2<5",      16'h9460,         20,   4,   NONE,  1,       0);
    step("SW RAM[3]=7",     16'h14c1,         22,   NONE,3,     7,       0);
    step("LW R5=RAM[3]",    16'h037e,         24,   5,   NONE,  7,       1);
    step("J to byte 0",     16'hd000,          0,   NONE,NONE,  0,       0);
    step("BEQ taken",       16'hb742,          6,   NONE,NONE,  0,       0);
    step("BEQ fallthrough", 16'hb281,          8,   NONE,NONE,  0,       0);
    step("BNE backward",    16'hc2bd,          4,   NONE,NONE,  0,       0);
    step("BNE fallthrough", 16'hc741,          6,   NONE,NONE,  0,       0);
    step("ADDI R6=2-3",     16'he5bd,          8,   6,   NONE,  16'hffff,0);
    step("ADD wrap + carry",16'h2d38,         10,   7,   NONE,  0,       1);
    step("Reserved A",      16'ha298,         12,   NONE,NONE,  0,       0);
    step("Reserved F",      16'hf298,         14,   NONE,NONE,  0,       0);
    $display("PASS: %0d directed instruction checks", count);
    $finish;
  end
endmodule
