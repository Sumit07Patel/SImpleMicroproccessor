// =========================================================
// alu.v
// 8-bit ALU supporting 8 arithmetic/logic operations, plus
// a pass-through mode used to implement the MOV (data
// transfer) instruction through the same execute stage.
// =========================================================
module alu #(
    parameter WIDTH = 8
)(
    input  wire [3:0]       op,
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    output reg  [WIDTH-1:0] result,
    output wire             zero
);

    localparam ADD    = 4'b0000,   // result = a + b
               SUB    = 4'b0001,   // result = a - b
               AND_OP = 4'b0010,   // result = a & b
               OR_OP  = 4'b0011,   // result = a | b
               XOR_OP = 4'b0100,   // result = a ^ b
               NOT_OP = 4'b0101,   // result = ~a
               SHL    = 4'b0110,   // result = a << 1
               SHR    = 4'b0111,   // result = a >> 1
               MOV_OP = 4'b1000;   // result = a  (register-to-register transfer)

    always @(*) begin
        case (op)
            ADD:    result = a + b;
            SUB:    result = a - b;
            AND_OP: result = a & b;
            OR_OP:  result = a | b;
            XOR_OP: result = a ^ b;
            NOT_OP: result = ~a;
            SHL:    result = a << 1;
            SHR:    result = a >> 1;
            MOV_OP: result = a;
            default: result = {WIDTH{1'b0}};
        endcase
    end

    assign zero = (result == {WIDTH{1'b0}});

endmodule
