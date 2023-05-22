// =========================================================
// cpu_top.v
// Single-cycle 8-bit CPU: program counter + ROM + register
// file + ALU + RAM, glued together by control_unit.
// Synthesizable, tested for use as a Vivado project top
// module (or instantiate from a board wrapper).
// =========================================================
module cpu_top(
    input wire clk,
    input wire rst
);

    // ---------------- Program Counter ----------------
    wire [7:0] pc_addr;
    wire       halt;

    program_counter #(.WIDTH(8)) PC (
        .clk(clk),
        .rst(rst),
        .en(~halt),
        .load(1'b0),
        .load_value(8'b0),
        .pc_out(pc_addr)
    );

    // ---------------- Instruction Memory (ROM) --------
    wire [15:0] instr;

    rom #(.ADDR_WIDTH(8), .DATA_WIDTH(16), .DEPTH(256)) IMEM (
        .clk(clk),
        .addr(pc_addr),
        .instr(instr)
    );

    // ---------------- Instruction Decode --------------
    wire [3:0] opcode = instr[15:12];
    wire [2:0] Rd     = instr[11:9];
    wire [2:0] Rs1f   = instr[8:6];
    wire [2:0] Rs2f   = instr[5:3];
    wire [7:0] imm    = instr[7:0];

    // ---------------- Control Unit ---------------------
    wire        reg_write, mem_write, mem_read;
    wire [1:0]  wb_sel;
    wire [3:0]  alu_op;

    control_unit CU (
        .opcode(opcode),
        .reg_write(reg_write),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .wb_sel(wb_sel),
        .alu_op(alu_op),
        .halt(halt)
    );

    // For STORE, the Rd field actually names the SOURCE register
    // whose value is written out to RAM, so redirect it onto the
    // rs1 read port.
    wire       is_store = (opcode == 4'b1010);
    wire [2:0] rs1_addr = is_store ? Rd : Rs1f;

    // ---------------- Register File ---------------------
    wire [7:0] rs1_data, rs2_data, wb_data;

    register_file #(.WIDTH(8), .REGS(8)) RF (
        .clk(clk),
        .rst(rst),
        .we(reg_write & ~halt),
        .rd_addr(Rd),
        .rs1_addr(rs1_addr),
        .rs2_addr(Rs2f),
        .wdata(wb_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    // ---------------- ALU --------------------------------
    wire [7:0] alu_result;
    wire       alu_zero;

    alu #(.WIDTH(8)) ALU0 (
        .op(alu_op),
        .a(rs1_data),
        .b(rs2_data),
        .result(alu_result),
        .zero(alu_zero)
    );

    // ---------------- Data Memory (RAM) -------------------
    wire [7:0] ram_dout;

    ram #(.ADDR_WIDTH(8), .DATA_WIDTH(8), .DEPTH(256)) DMEM (
        .clk(clk),
        .we(mem_write & ~halt),
        .addr(imm),
        .din(rs1_data),
        .dout(ram_dout)
    );

    // ---------------- Writeback Mux -----------------------
    assign wb_data = (wb_sel == 2'b01) ? ram_dout :
                      (wb_sel == 2'b10) ? imm      :
                                          alu_result;

endmodule
