// =========================================================
// control_unit.v
// Decodes the 4-bit opcode field into datapath control
// signals for the single-cycle CPU.
// =========================================================
module control_unit(
    input  wire [3:0] opcode,
    output reg         reg_write,   // write ALU/MEM/IMM result back to register file
    output reg         mem_write,   // write rs1_data into RAM at [imm]
    output reg         mem_read,    // (informational - RAM output is always valid)
    output reg  [1:0]  wb_sel,      // 00 = ALU result, 01 = RAM data, 10 = immediate
    output reg  [3:0]  alu_op,
    output reg          halt
);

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

    always @(*) begin
        // defaults (NOP)
        reg_write = 1'b0;
        mem_write = 1'b0;
        mem_read  = 1'b0;
        wb_sel    = 2'b00;
        alu_op    = 4'b0000;
        halt      = 1'b0;

        case (opcode)
            // ---- 8 arithmetic / logic operations ----
            ADD, SUB, AND_OP, OR_OP, XOR_OP, NOT_OP, SHL, SHR: begin
                reg_write = 1'b1;
                alu_op    = opcode;
                wb_sel    = 2'b00;
            end

            // ---- data transfer operations ----
            MOV: begin                 // Rd = Rs1  (register to register)
                reg_write = 1'b1;
                alu_op    = MOV;
                wb_sel    = 2'b00;
            end
            LOAD: begin                // Rd = MEM[imm]
                reg_write = 1'b1;
                mem_read  = 1'b1;
                wb_sel    = 2'b01;
            end
            STORE: begin               // MEM[imm] = R(rd-field)
                mem_write = 1'b1;
            end
            LOADI: begin               // Rd = imm
                reg_write = 1'b1;
                wb_sel    = 2'b10;
            end

            HALT_OP: begin
                halt = 1'b1;
            end

            default: ; // treat unknown opcode as NOP
        endcase
    end

endmodule
