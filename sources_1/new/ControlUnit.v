module ControlUnit(
    input  wire [5:0]  opcode,
    output reg         reg_dst,
    output reg         alu_src,
    output reg         mem_to_reg,
    output reg         reg_write,
    output reg         mem_read,
    output reg         mem_write,
    output reg         branch,
    output reg [2:0]   alu_op
);
    // MIPS指令opcode定义
    localparam OP_R    = 6'b000000; // R型指令
    localparam OP_ADDI = 6'b001000; // addi
    localparam OP_LW   = 6'b100011; // lw
    localparam OP_SW   = 6'b101011; // sw
    localparam OP_BEQ  = 6'b000100; // beq

    always @(*) begin
        // 默认控制信号（NOP）
        reg_dst    = 1'b0;
        alu_src    = 1'b0;
        mem_to_reg = 1'b0;
        reg_write  = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        branch     = 1'b0;
        alu_op     = 3'b000;

        case (opcode)
            OP_R: begin // R型（add/sub）
                reg_dst    = 1'b1;   // 写rd寄存器
                alu_src    = 1'b0;   // ALU输入B=寄存器数据
                mem_to_reg = 1'b0;   // 写数据=ALU结果
                reg_write  = 1'b1;   // 允许写寄存器
                alu_op     = 3'b010; // ALU运算由funct决定
            end
            OP_ADDI: begin // addi
                reg_dst    = 1'b0;   // 写rt寄存器
                alu_src    = 1'b1;   // ALU输入B=立即数
                mem_to_reg = 1'b0;   // 写数据=ALU结果
                reg_write  = 1'b1;   // 允许写寄存器
                alu_op     = 3'b000; // ALU做加法
            end
            OP_LW: begin // lw
                reg_dst    = 1'b0;   // 写rt寄存器
                alu_src    = 1'b1;   // ALU输入B=立即数（计算地址）
                mem_to_reg = 1'b1;   // 写数据=存储器读结果
                reg_write  = 1'b1;   // 允许写寄存器
                mem_read   = 1'b1;   // 允许读存储器
                alu_op     = 3'b000; // ALU做加法
            end
            OP_SW: begin // sw
                alu_src    = 1'b1;   // ALU输入B=立即数（计算地址）
                mem_write  = 1'b1;   // 允许写存储器
                alu_op     = 3'b000; // ALU做加法
            end
            OP_BEQ: begin // beq
                alu_src    = 1'b0;   // ALU输入B=寄存器数据
                branch     = 1'b1;   // 允许分支
                alu_op     = 3'b001; // ALU做减法（判断相等）
            end
        endcase
    end
endmodule