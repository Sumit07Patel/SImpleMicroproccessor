// =========================================================
// register_file.v
// 8 general-purpose 8-bit registers (R0-R7).
// Two asynchronous read ports (Rs1, Rs2), one synchronous
// write port (Rd) - standard register-file shape.
// =========================================================
module register_file #(
    parameter WIDTH = 8,
    parameter REGS  = 8
)(
    input  wire                       clk,
    input  wire                       rst,
    input  wire                       we,
    input  wire [$clog2(REGS)-1:0]    rd_addr,
    input  wire [$clog2(REGS)-1:0]    rs1_addr,
    input  wire [$clog2(REGS)-1:0]    rs2_addr,
    input  wire [WIDTH-1:0]           wdata,
    output wire [WIDTH-1:0]           rs1_data,
    output wire [WIDTH-1:0]           rs2_data
);

    reg [WIDTH-1:0] regs [0:REGS-1];
    integer i;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < REGS; i = i + 1)
                regs[i] <= {WIDTH{1'b0}};
        end else if (we) begin
            regs[rd_addr] <= wdata;
        end
    end

    assign rs1_data = regs[rs1_addr];
    assign rs2_data = regs[rs2_addr];

endmodule
