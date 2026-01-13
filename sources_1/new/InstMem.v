module InstMem(
    input  wire [31:0] addr,
    output reg [31:0]  instr
);
    reg [31:0] mem [0:63]; // 64条指令空间
    integer i; // 变量声明移到块外

    // 初始化测试程序
    initial begin
        mem[0] = 32'h20020005; // addi $v0, $zero, 5   
        mem[1] = 32'h20030003; // addi $v1, $zero, 3   
        mem[2] = 32'h00431820; // add  $v1, $v0, $v1   
        mem[3] = 32'h00622022; // sub  $a0, $v1, $v0   
        mem[4] = 32'hac040000; // sw   $a0, 0($zero)   
        mem[5] = 32'h8c050000; // lw   $a1, 0($zero)   
        mem[6] = 32'h10a00001; // beq  $a1, $zero, 4   
        mem[7] = 32'h20080000; // addi $t0, $zero, 0   
        mem[8] = 32'h2008000F; // addi $t0, $zero, 15  
        // 其余地址填充NOP
        for (i = 9; i < 64; i = i + 1) begin // 显式写i = i + 1
            mem[i] = 32'h00000000;
        end
    end

    // 按字对齐访问
    always @(*) begin
        instr = mem[addr[7:2]];
    end
endmodule