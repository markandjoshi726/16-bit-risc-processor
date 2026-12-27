`timescale 1ns/1ps
module tb_smoke;
  reg clk = 0;
  wire [15:0] pc_out, instruction_out, data_out;
  wire write_out;
  Risc_16_bit dut(.clk(clk), .trace_pc(pc_out), .trace_instr(instruction_out),
                  .trace_write_data(data_out), .trace_write_en(write_out));
  always #5 clk = ~clk;
  initial begin
    #1;
    if (pc_out !== 16'd0 || ^instruction_out === 1'bx)
      $fatal(1, "Check initial PC and test.prog");
    // Seed a distinct value so a missing store cannot pass by coincidence.
    dut.DU.dm.memory[1] = 16'hbeef;
    repeat (6) begin
      @(negedge clk);
      $display("PC=%h instruction=%h", pc_out, instruction_out);
      if (^pc_out === 1'bx || ^instruction_out === 1'bx)
        $fatal(1, "Unknown PC or instruction");
    end
    if (pc_out !== 16'd6 || dut.DU.dm.memory[1] !== 16'd2 ||
        dut.DU.reg_file.reg_array[0] !== 16'd2 || dut.DU.reg_file.reg_array[1] !== 16'd1 ||
        dut.DU.reg_file.reg_array[2] !== 16'd2)
      $fatal(1, "Unexpected program result");
    $display("PASS: instruction fetch smoke test");
    $finish;
  end
endmodule
