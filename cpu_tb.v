// =========================================================
// cpu_tb.v
// Simple testbench: resets the CPU, lets the demo program
// run to completion (HALT), then prints every register and
// the RAM location touched by STORE/LOAD.
// Set this file as the simulation top module in Vivado.
// =========================================================
`timescale 1ns/1ps

module cpu_tb;

    reg clk;
    reg rst;

    cpu_top DUT (
        .clk(clk),
        .rst(rst)
    );

    // 100 MHz clock
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        rst = 1'b1;
        #12;
        rst = 1'b0;

        // 14 instructions, a few cycles of fetch latency margin
        #300;

        $display("---------------------------------------");
        $display(" Final register contents");
        $display("---------------------------------------");
        $display("R0 = %0d", DUT.RF.regs[0]);   // expect 10
        $display("R1 = %0d", DUT.RF.regs[1]);   // expect 3
        $display("R2 = %0d", DUT.RF.regs[2]);   // expect 20 (10<<1, overwritten after ADD)
        $display("R3 = %0d", DUT.RF.regs[3]);   // expect 5  (10>>1, overwritten after SUB)
        $display("R4 = %0d", DUT.RF.regs[4]);   // expect 3  (MOV R4,R1, overwritten after AND)
        $display("R5 = %0d", DUT.RF.regs[5]);   // expect 10 (LOAD from RAM[32], overwritten after OR)
        $display("R6 = %0d", DUT.RF.regs[6]);   // expect 9  (R0 ^ R1)
        $display("R7 = %0d", DUT.RF.regs[7]);   // expect ~10
        $display("RAM[32] = %0d", DUT.DMEM.mem[32]); // expect 10

        $display("---------------------------------------");
        $finish;
    end

endmodule
