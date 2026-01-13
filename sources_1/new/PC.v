module PC(
    input  wire        clk,
    input  wire        rst,
    input  wire        branch,
    input  wire [31:0] branch_addr,
    output reg [31:0]  pc,
    output wire [31:0] pc_next
);
    // 顺序执行：PC+4（MIPS指令4字节对齐）
    assign pc_next = branch ? branch_addr : (pc + 4);

    always @(posedge clk or posedge rst) begin
        if (rst)
            pc <= 32'h00000000; // 复位后从地址0开始执行
        else
            pc <= pc_next;
    end
endmodule