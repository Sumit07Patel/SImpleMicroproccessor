// =========================================================
// rom.v
// 16-bit-wide instruction memory, 256 words deep.
// Synchronous read (matches Vivado block-RAM inference
// rules), preloaded with a demo program that exercises
// every opcode.
//
// Instruction formats (16 bits total):
//
//   R-type  (ADD,SUB,AND,OR,XOR,NOT,SHL,SHR,MOV)
//     [15:12] opcode
//     [11:9]  Rd    (destination register)
//     [8:6]   Rs1   (source register 1)
//     [5:3]   Rs2   (source register 2, unused by NOT/SHL/SHR)
//     [2:0]   unused
//
//   I-type  (LOADI, LOAD, STORE, HALT)
//     [15:12] opcode
//     [11:9]  Rd    (LOADI/LOAD: destination reg. STORE: source reg 
//             to write to RAM)
//     [8]     unused
//     [7:0]   imm   (immediate value, or RAM address for LOAD/STORE)
// =========================================================
module rom #(
    parameter ADDR_WIDTH = 8,
    parameter DATA_WIDTH = 16,
    parameter DEPTH      = 256
)(
    input  wire                  clk,
    input  wire [ADDR_WIDTH-1:0] addr,
    output reg  [DATA_WIDTH-1:0] instr
);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Opcodes - MUST match control_unit.v and alu.v
    localparam ADD     = 4'b0000,
               SUB     = 4'b0001,
               AND_OP  = 4'b0010,
               OR_OP   = 4'b0011,
               XOR_OP  = 4'b0100,
               NOT_OP  = 4'b0101,
               SHL     = 4'b0110,
               SHR     = 4'b0111,
               MOV     = 4'b1000,
               LOAD    = 4'b1001,
               STORE   = 4'b1010,
               LOADI   = 4'b1011,
               HALT_OP = 4'b1111;

    initial begin
        // ---- Demo program: exercises all 8 ALU ops + data transfer ----
        mem[0]  = {LOADI,  3'd0, 1'b0, 8'd10};         // R0 = 10
        mem[1]  = {LOADI,  3'd1, 1'b0, 8'd3};          // R1 = 3
        mem[2]  = {ADD,    3'd2, 3'd0, 3'd1, 3'b000};  // R2 = R0 + R1
        mem[3]  = {SUB,    3'd3, 3'd0, 3'd1, 3'b000};  // R3 = R0 - R1
        mem[4]  = {AND_OP, 3'd4, 3'd0, 3'd1, 3'b000};  // R4 = R0 & R1
        mem[5]  = {OR_OP,  3'd5, 3'd0, 3'd1, 3'b000};  // R5 = R0 | R1
        mem[6]  = {XOR_OP, 3'd6, 3'd0, 3'd1, 3'b000};  // R6 = R0 ^ R1
        mem[7]  = {NOT_OP, 3'd7, 3'd0, 3'd0, 3'b000};  // R7 = ~R0
        mem[8]  = {SHL,    3'd2, 3'd0, 3'd0, 3'b000};  // R2 = R0 << 1
        mem[9]  = {SHR,    3'd3, 3'd0, 3'd0, 3'b000};  // R3 = R0 >> 1
        mem[10] = {MOV,    3'd4, 3'd1, 3'd0, 3'b000};  // R4 = R1  (data transfer)
        mem[11] = {STORE,  3'd0, 1'b0, 8'd32};         // MEM[32] = R0
        mem[12] = {LOAD,   3'd5, 1'b0, 8'd32};         // R5 = MEM[32]
        mem[13] = {HALT_OP,3'd0, 1'b0, 8'd0};          // stop execution

        // To load a program from an external .mem file instead, comment
        // the block above out and use:
        // $readmemb("program.mem", mem);
    end

    always @(posedge clk) begin
        instr <= mem[addr];
    end

endmodule
