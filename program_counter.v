// =========================================================
// program_counter.v
// Simple 8-bit program counter with synchronous reset,
// count-enable, and a synchronous load path (kept in for
// future branch/jump support, unused by the demo ISA).
// =========================================================
module program_counter #(
    parameter WIDTH = 8
)(
    input  wire             clk,
    input  wire             rst,
    input  wire             en,          // count enable (1 = advance PC each clock)
    input  wire             load,        // synchronous load (for future branch support)
    input  wire [WIDTH-1:0] load_value,
    output reg  [WIDTH-1:0] pc_out
);

    always @(posedge clk or posedge rst) begin
        if (rst)
            pc_out <= {WIDTH{1'b0}};
        else if (load)
            pc_out <= load_value;
        else if (en)
            pc_out <= pc_out + 1'b1;
    end

endmodule
