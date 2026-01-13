module RegFile(
    input  wire        clk,
    input  wire        rst,
    input  wire        we,
    input  wire [4:0]  ra1,
    input  wire [4:0]  ra2,
    input  wire [4:0]  wa,
    input  wire [31:0] wd,
    output reg [31:0]  rd1,
    output reg [31:0]  rd2,
    output reg [31:0]  reg_t0  // 修正：仅输出$t0（地址8）的值，用于LED显示（替代数组端口）
);
    reg [31:0] regs [0:31]; // 内部寄存器数组（不暴露为端口）
    integer i; // 循环变量（模块内声明）

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // 复位：所有内部寄存器置0
            for (i = 0; i < 32; i = i + 1) begin
                regs[i] <= 32'h00000000;
            end
            reg_t0 <= 32'h00000000; // 复位$t0输出
        end else if (we && wa != 5'b00000) begin
            // 写使能有效且不是$0，写入内部寄存器
            regs[wa] <= wd;
            // 若写的是$t0（地址8），同步更新输出端口
            if (wa == 5'd8) begin
                reg_t0 <= wd;
            end
        end else begin
            // 无写操作时，$t0输出跟随内部寄存器值（避免 latch）
            reg_t0 <= regs[5'd8];
        end
    end

    // 异步读：$0恒为0，其他地址读内部寄存器
    always @(*) begin
        rd1 = (ra1 == 5'b00000) ? 32'h00000000 : regs[ra1];
        rd2 = (ra2 == 5'b00000) ? 32'h00000000 : regs[ra2];
    end
endmodule