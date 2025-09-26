`timescale 1ns/1ps

module tb_inverse_3x3;
    reg aclk = 0;
    reg aresetn = 0;
    reg mat_set = 0;
    reg mat_en = 0;
    reg [32*9-1:0] mat_ai;
    wire mat_ready;
    wire res_valid;
    wire res_last;
    wire [31:0] res_value0;

    // 实例化待测模块
    inverse_3x3 uut (
        .aclk(aclk),
        .aresetn(aresetn),
        .mat_set(mat_set),
        .mat_ready(mat_ready),
        .mat_en(mat_en),
        .mat_ai(mat_ai),
        .res_valid(res_valid),
        .res_last(res_last),
        .res_value0(res_value0)
    );

    // 时钟生成
    always #5 aclk = ~aclk;

    // 输入矩阵存储
    reg [32*9-1:0] mat_mem [0:99]; // 假设最多100组
    integer i, n;

    initial begin
        // 复位
        aresetn = 0;
        #20;
        aresetn = 1;

        // 读取矩阵数据（每行9个32位数拼接成288位十六进制，见input_mat.hex）
        $readmemh("/mnt/e/dev/舒尔消元的源码/test_data/Inverse3x3/input_mat.hex", mat_mem);
        n = 0;

        // 依次输入每组矩阵
        for (i = 0; i < 100; i = i + 1) begin
            mat_ai = mat_mem[i];
            mat_set = 1;
            mat_en = 1;
            #10;
            mat_set = 0;
            mat_en = 0;

            // 等待结果输出
            wait(res_valid);
            $display("Result: %h", res_value0);

            // 等待res_last，表示一组输出结束
            wait(res_last);
            #10;
        end

        $finish;
    end
endmodule