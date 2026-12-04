`timescale 1ns/1ps

module vending_machine (
			input wire	 clk, rst_n,
			input wire [1:0] select,
			input wire [3:0] coin,
			input wire	 coin_valid, confirm,
			output wire	 coin_ready,
			output reg	 insufficient, dispense, change_valid,
			output reg [1:0] drink,
			output reg [7:0] refund, change
			);

  localparam [1:0] IDLE   = 2'b00,
                   PAY    = 2'b01,
                   RESULT = 2'b10;

  reg [1:0]	   state;
  reg [7:0]	   balance, price;

  wire [8:0]	   sum;
  wire		   coin_legal;

  // 计算投币后的累计金额
  assign sum = {1'b0, balance} + {5'b0, coin};

  // 判断钱币面值是否合法
  assign coin_legal = (coin == 4'd1) ||
                      (coin == 4'd5) ||
                      (coin == 4'd10);

  // 投币允许条件及溢出检测
  assign coin_ready = (state == PAY) &&
                      !confirm &&
                      coin_legal &&
                      !sum[8];

  always @(posedge clk or negedge rst_n) begin

    if (!rst_n) begin
      state        <= IDLE;
      balance      <= 8'd0;
      price        <= 8'd0;
      drink        <= 2'b00;
      insufficient <= 1'b0;
      dispense     <= 1'b0;
      change_valid <= 1'b0;
      refund       <= 8'd0;
      change       <= 8'd0;
    end
    
    else begin
      // 默认清除交易输出
      insufficient <= 1'b0;
      dispense     <= 1'b0;
      change_valid <= 1'b0;
      refund       <= 8'd0;
      change       <= 8'd0;

      case (state)

        // 等待选择饮料
        IDLE: begin
          balance <= 8'd0;

          if (select != 2'b00) begin
            drink <= select;

            case (select)
              2'b01: price <= 8'd2;
              2'b10: price <= 8'd4;
              2'b11: price <= 8'd5;
              default: price <= 8'd0;
            endcase

            state <= PAY;
          end
        end

        // 投币与交易结算
        PAY: begin

          if (confirm) begin

            // 金额不足
            if (balance < price) begin
              insufficient <= 1'b1;
              refund <= balance;
            end

            else begin
              dispense <= 1'b1;

              // 金额有余
              if (balance > price) begin
                change_valid <= 1'b1;
                change <= balance - price;
              end
            end

            balance <= 8'd0;
            state <= RESULT;
          end

          // 有效投币
          else if (coin_valid && coin_ready) begin
            balance <= sum[7:0];
          end
        end

        // 结束交易
        RESULT: begin
          state <= IDLE;
        end
	
        // 异常状态恢复
        default: begin
          state <= IDLE;
          balance <= 8'd0;
        end

      endcase
    end
  end

endmodule
