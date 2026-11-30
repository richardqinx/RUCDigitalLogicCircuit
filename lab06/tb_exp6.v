`timescale 1ns/1ps

module tb_exp6;

  // 测试输入
  reg CP;
  reg X;

  // 被测电路输出
  wire Y;

  // 参考状态与检查次数
  reg [1:0] expected_state;
  integer   passed_checks;
  
  // 实例化被测模块
  exp6 dut (
            .CP(CP),
            .X(X),
            .Y(Y)
	    );
  
  // 产生周期为10ns的时钟
  // 时钟下降沿发生在5ns、15ns、25ns等时刻
  always #5 CP = ~CP;

  // 检查输出Y
  task check_output;
    reg expected_y;
    begin
      expected_y = ~X | expected_state[1];
      
      if (Y !== expected_y) begin
        $display(
                 "OUTPUT ERROR: time=%0t X=%b Q1Q0=%b Y=%b expected_Y=%b",
                 $time,
                 X,
                 {dut.Q1, dut.Q0},
                 Y,
                 expected_y
                 );
	
        $fatal(1, "Output verification failed");
      end
    end
  endtask
  
  // 初始化及激励信号
  initial begin
    
    CP = 1'b1;
    X  = 1'b0;
    
    expected_state = 2'b00;
    passed_checks = 0;
    
    // 初始化被测触发器
    // 原电路没有复位端，此初始化仅用于仿真
    dut.Q0 = 1'b0;
    dut.Q1 = 1'b0;
    
    // 设置时间显示格式
    $timeformat(-9, 0, " ns", 8);

    // 生成VCD波形文件
    $dumpfile("exp6.vcd");
    $dumpvars(0, tb_exp6);

    $display("==================================");
    $display("Experiment 6 Simulation Start");
    $display("==================================");

    // 第一阶段：X=0，加计数
    // 在5、15、25、35ns发生四次计数
    #42;
    X = 1'b1;

    // 检查输入变化后的组合逻辑输出
    #1;
    check_output();
    
    // 第二阶段：X=1，减计数
    // 在45、55、65、75ns发生四次计数
    #39;
    X = 1'b0;

    #1;
    check_output();

    // 第三阶段：X=0，加计数
    // 在85、95、105、115ns发生四次计数
    #39;
    X = 1'b1;
    
    #1;
    check_output();

    // 第四阶段：X=1，减计数
    // 在125、135、145、155ns发生四次计数
    #39;

    // 检查测试次数
    if (passed_checks != 16) begin
      $fatal(
             1,
             "Unexpected check count: %0d",
             passed_checks
             );
    end

    $display("==================================");
    $display("All %0d clock checks passed", passed_checks);
    $display("All 3 input-change checks passed");
    $display("Experiment 6 Simulation Finished");
    $display("==================================");
    
    $finish;
  end

  // 每次时钟下降沿进行状态检查
  always @(negedge CP) begin

    // 根据控制信号计算理论下一状态
    if (X == 1'b0) begin
      expected_state = expected_state + 2'd1;
    end
    else begin
      expected_state = expected_state - 2'd1;
    end
    
    // 等待非阻塞赋值完成
    #1;

    // 检查触发器状态
    if ({dut.Q1, dut.Q0} !== expected_state) begin

      $display(
               "STATE ERROR: time=%0t X=%b actual=%b expected=%b",
               $time,
               X,
               {dut.Q1, dut.Q0},
               expected_state
               );

      $fatal(1, "State verification failed");
    end

    // 检查输出信号
    check_output();

    passed_checks = passed_checks + 1;

    // 显示当前状态
    $display(
             "time=%0t X=%b Q1=%b Q0=%b Y=%b state=%b",
             $time,
             X,
             dut.Q1,
             dut.Q0,
             Y,
             {dut.Q1, dut.Q0}
             );

  end

endmodule

