module CPU_Testbench;
    reg clk;
    reg rst;
    wire [3:0] led;

    CPU_Top uut(
        .clk(clk),
        .rst(rst),
        .led(led)
    );

    // 时钟生成（100MHz→10ns周期）
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // 测试流程
    initial begin
        rst = 1'b1; // 复位
        #20;
        rst = 1'b0; // 释放复位
        #200; // 运行10个时钟周期（覆盖所有测试指令）
        $finish;
    end

    // 波形记录
    initial begin
        $dumpfile("cpu_wave.vcd");
        $dumpvars(0, CPU_Testbench);
    end
endmodule