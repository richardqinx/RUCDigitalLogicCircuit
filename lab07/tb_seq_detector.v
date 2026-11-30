`timescale 1ns/1ps

module tb_seq_detector;
  
  reg clk;
  reg rst_n;
  reg x;
  wire y;

  localparam [11:0] INPUT_SEQ = 12'b010110001110;
  localparam [11:0] EXPECTED  = 12'b000010110110;

  reg [11:0]	    actual;
  integer	    i;

  seq_detector dut (
		    .clk   (clk),
		    .rst_n (rst_n),
		    .x     (x),
		    .y     (y)
		    );

  // 产生周期为 10 ns 的时钟信号
  initial clk = 1'b0;
  always #5 clk = ~clk;

  initial begin
    // 生成 VCD 波形文件
    $dumpfile("seq_detector.vcd");
    $dumpvars(0, tb_seq_detector);

    // 初始化
    rst_n  = 1'b0;
    x      = 1'b0;
    actual = 12'b0;

    // 复位两个时钟周期
    repeat (2) @(negedge clk);
    rst_n = 1'b1;

    $display("Cycle  X  Y  Expected");

    // 从最高位开始依次输入测试数码
    for (i = 11; i >= 0; i = i - 1) begin
      x = INPUT_SEQ[i];

      // 等待时钟上升沿及寄存器更新
      @(posedge clk);
      #1;

      actual[i] = y;

      $display("%5d  %b  %b  %b",
               12-i, x, y, EXPECTED[i]);

      // 自动检查输出结果
      if (y !== EXPECTED[i]) begin
        $fatal(1, "Test failed at cycle %0d", 12-i);
      end

      @(negedge clk);
    end

    $display("Input:    %b", INPUT_SEQ);
    $display("Output:   %b", actual);
    $display("Expected: %b", EXPECTED);
    $display("PASS: All 12 tests passed.");
    
    $finish;
  end

endmodule
