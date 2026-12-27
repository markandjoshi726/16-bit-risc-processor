`timescale 1ns/1ps
module tb_smoke;
  reg clk = 0;
  Risc_16_bit dut(.clk(clk));
  always #5 clk = ~clk;
  initial begin
    #1;
    if (dut.DU.pc_current !== 16'd0 || ^dut.DU.instr === 1'bx)
      $fatal(1, "Check initial PC and test.prog");
    repeat (6) begin
      @(negedge clk);
      $display("PC=%h instruction=%h", dut.DU.pc_current, dut.DU.instr);
      if (^dut.DU.pc_current === 1'bx || ^dut.DU.instr === 1'bx)
        $fatal(1, "Unknown PC or instruction");
    end
    $display("PASS: instruction fetch smoke test");
    $finish;
  end
endmodule
