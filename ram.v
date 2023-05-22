// =========================================================
// ram.v
// 8-bit-wide, 256-byte data memory used for LOAD / STORE.
// Synchronous write, synchronous (registered) read - this
// shape infers cleanly as Block RAM in Vivado.
// =========================================================
module ram #(
    parameter ADDR_WIDTH = 8,
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 256
)(
    input  wire                  clk,
    input  wire                  we,     // write enable
    input  wire [ADDR_WIDTH-1:0] addr,
    input  wire [DATA_WIDTH-1:0] din,
    output reg  [DATA_WIDTH-1:0] dout
);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    integer k;
    initial begin
        for (k = 0; k < DEPTH; k = k + 1)
            mem[k] = {DATA_WIDTH{1'b0}};
    end

    always @(posedge clk) begin
        if (we)
            mem[addr] <= din;
        dout <= mem[addr];
    end

endmodule
