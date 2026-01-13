module ALU(
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [2:0]  alu_op,
    output reg [31:0]  result,
    output wire        zero
);
    assign zero = (result == 32'h00000000); // 结果为0则置1

    always @(*) begin
        case (alu_op)
            3'b000: result = a + b;         // 加法（add/addi/lw/sw）
            3'b001: result = a - b;         // 减法（beq）
            3'b010: result = a + b;         // R型add（实际需解析funct，简化版）
            default: result = 32'h00000000;
        endcase
    end
endmodule