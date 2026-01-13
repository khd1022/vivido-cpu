module CPU_Top(
    // Basys3引脚定义（输入输出）
    input  wire        clk,        // 板载时钟（100MHz，引脚W5）
    input  wire        rst,        // 复位按键（低有效，引脚C12）
    output wire [3:0]  led         // LED显示寄存器$t0的值（引脚H17-H20）
);
    // 内部信号定义
    wire [31:0] pc;         // PC当前地址
    wire [31:0] pc_next;    // PC下一个地址
    wire [31:0] instr;      // 当前指令
    wire [31:0] reg_rd1;    // 寄存器堆读端口1数据
    wire [31:0] reg_rd2;    // 寄存器堆读端口2数据
    wire [31:0] alu_a;      // ALU输入A
    wire [31:0] alu_b;      // ALU输入B
    wire [31:0] alu_result; // ALU运算结果
    wire        alu_zero;   // ALU零标志（beq分支判断）
    wire [31:0] mem_rd;     // 数据存储器读数据
    wire [31:0] reg_wd;     // 寄存器堆写数据
    wire [4:0]  reg_wa;     // 寄存器堆写地址

    // 控制信号（来自ControlUnit）
    wire        reg_dst;    // 寄存器写地址选择（rt/rd）
    wire        alu_src;    // ALU输入B选择（寄存器数据/立即数）
    wire        mem_to_reg; // 寄存器写数据选择（ALU结果/存储器数据）
    wire        reg_write;  // 寄存器堆写使能
    wire        mem_read;   // 数据存储器读使能
    wire        mem_write;  // 数据存储器写使能
    wire        branch;     // 分支使能
    wire [2:0]  alu_op;     // ALU运算类型

    // 模块实例化
    PC pc_unit(
        .clk(clk),
        .rst(rst),
        .branch(branch & alu_zero),
        .branch_addr(pc + 4 + {{14{instr[15]}}, instr[15:0], 2'b00}),
        .pc(pc),
        .pc_next(pc_next)
    );

    InstMem inst_mem(
        .addr(pc),
        .instr(instr)
    );

    ControlUnit ctrl_unit(
        .opcode(instr[31:26]),
        .reg_dst(reg_dst),
        .alu_src(alu_src),
        .mem_to_reg(mem_to_reg),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .branch(branch),
        .alu_op(alu_op)
    );

    RegFile reg_file(
        .clk(clk),
        .rst(rst),
        .we(reg_write),
        .ra1(instr[25:21]),
        .ra2(instr[20:16]),
        .wa(reg_wa),
        .wd(reg_wd),
        .rd1(reg_rd1),
        .rd2(reg_rd2)
    );

    ALU alu_unit(
        .a(reg_rd1),
        .b(alu_b),
        .alu_op(alu_op),
        .result(alu_result),
        .zero(alu_zero)
    );

    DataMem data_mem(
        .clk(clk),
        .we(mem_write),
        .re(mem_read),
        .addr(alu_result),
        .wd(reg_rd2),
        .rd(mem_rd)
    );

    // 多路选择器（数据通路选择）
    assign reg_wa = reg_dst ? instr[15:11] : instr[20:16]; // 写地址：rd/rt
    assign alu_b = alu_src ? {{16{instr[15]}}, instr[15:0]} : reg_rd2; // ALU输入B：立即数/寄存器
    assign reg_wd = mem_to_reg ? mem_rd : alu_result; // 写数据：存储器/ALU

    // LED输出（显示寄存器$t0（地址8）的低4位）
    assign led = reg_file.reg_t0[3:0]; // 修正：读取专门的$t0输出端口
endmodule