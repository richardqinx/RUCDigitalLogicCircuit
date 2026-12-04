`timescale 1ns/1ps
module tb_vending_machine;
  reg clk = 1'b0;
  reg rst_n = 1'b0;
  reg [1:0] select = 2'b00;
  reg [3:0] coin = 4'd0;
  reg	    coin_valid = 1'b0, confirm = 1'b0;
  wire	    coin_ready, insufficient, dispense, change_valid;
  wire [1:0] drink;
  wire [7:0] refund, change;

  vending_machine dut (
		       .clk(clk), .rst_n(rst_n), .select(select),
		       .coin(coin), .coin_valid(coin_valid), .confirm(confirm),
		       .coin_ready(coin_ready), .insufficient(insufficient),
		       .dispense(dispense), .change_valid(change_valid),
		       .drink(drink), .refund(refund), .change(change)
		       );
  always #5 clk = ~clk;

  task automatic choose(input [1:0] code);
    begin
      @(negedge clk); select = code;
      @(negedge clk); select = 2'b00;
    end
  endtask

  task automatic insert_coin(input [3:0] value, input accepted);
    begin
      @(negedge clk);
      coin = value; coin_valid = 1'b1;
      #1;
      if (coin_ready !== accepted)
        $fatal(1, "Unexpected coin_ready");
      @(negedge clk);
      coin_valid = 1'b0; coin = 4'd0;
    end
  endtask

  task automatic check_result(
			      input [1:0] expected_drink,
			      input	  exp_insufficient, exp_dispense, exp_change_valid,
			      input [7:0] exp_refund, exp_change
			      );
    begin
      @(negedge clk); confirm = 1'b1;
      @(posedge clk); #1;
      if ({insufficient, dispense, change_valid, refund, change}
          !== {exp_insufficient, exp_dispense, exp_change_valid,
               exp_refund, exp_change})
        $fatal(1, "Incorrect transaction result");
      if (exp_dispense && drink !== expected_drink)
        $fatal(1, "Incorrect drink selection");
      @(negedge clk); confirm = 1'b0;
      @(posedge clk); #1;
      if ({insufficient, dispense, change_valid, refund, change}
          !== 19'd0)
        $fatal(1, "Result must last one clock cycle");
    end
  endtask
  
  initial begin
    $dumpfile("vending_machine.vcd");
    $dumpvars(0, tb_vending_machine);
    repeat (2) @(negedge clk);
    rst_n = 1'b1;

    choose(2'b10);
    insert_coin(4'd1, 1'b1); insert_coin(4'd1, 1'b1);
    check_result(2'b10, 1'b1, 1'b0, 1'b0, 8'd2, 8'd0);

    choose(2'b01);
    insert_coin(4'd1, 1'b1); insert_coin(4'd1, 1'b1);
    check_result(2'b01, 1'b0, 1'b1, 1'b0, 8'd0, 8'd0);

    choose(2'b11); insert_coin(4'd5, 1'b1);
    check_result(2'b11, 1'b0, 1'b1, 1'b0, 8'd0, 8'd0);

    choose(2'b10); insert_coin(4'd5, 1'b1);
    check_result(2'b10, 1'b0, 1'b1, 1'b1, 8'd0, 8'd1);

    choose(2'b01); insert_coin(4'd10, 1'b1);
    check_result(2'b01, 1'b0, 1'b1, 1'b1, 8'd0, 8'd8);

    choose(2'b11);
    insert_coin(4'd1, 1'b1); insert_coin(4'd5, 1'b1);
    insert_coin(4'd10, 1'b1);
    check_result(2'b11, 1'b0, 1'b1, 1'b1, 8'd0, 8'd11);

    choose(2'b10); insert_coin(4'd2, 1'b0);
    check_result(2'b10, 1'b1, 1'b0, 1'b0, 8'd0, 8'd0);

    choose(2'b11);
    repeat (25) insert_coin(4'd10, 1'b1);
    insert_coin(4'd5, 1'b1); insert_coin(4'd1, 1'b0);
    check_result(2'b11, 1'b0, 1'b1, 1'b1, 8'd0, 8'd250);

    $display("All 8 test cases passed.");
    $finish;
  end
endmodule
