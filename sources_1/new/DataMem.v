module DataMem(
    input  wire        clk,
    input  wire        we,
    input  wire        re,
    input  wire [31:0] addr,
    input  wire [31:0] wd,
    output reg [31:0]  rd
);
    reg [31:0] mem [0:63]; // 64字数据空间
    integer i; // 关键修正：将变量声明移到initial块外部（模块内）

    // 复位初始化（变量i已在块外声明）
    initial begin
        for (i = 0; i < 64; i = i + 1) begin // 循环语法修正：显式写i = i + 1
            mem[i] = 32'h00000000; // 用=而非<=（initial块中推荐用阻塞赋值）
        end
    end

    // 同步写
    always @(posedge clk) begin
        if (we) begin
            mem[addr[7:2]] <= wd; // 按字对齐写
        end
    end

    // 异步读
    always @(*) begin
        if (re) begin
            rd = mem[addr[7:2]]; // 按字对齐读
        end else begin
            rd = 32'h00000000;
        end
    end
endmodule