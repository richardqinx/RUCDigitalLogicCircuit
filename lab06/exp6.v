module exp6 (
	     input wire CP,
	     input wire X,
	     output wire Y
);
  // 两个T触发器的状态输出
  reg Q0;
  reg Q1;

  // 两个触发器均在CP下降沿更新状态
  always @(negedge CP) begin
    Q0 <= ~Q0;
    Q1 <= Q1 ^ X ^ Q0;
  end
  // 与非门输出
  assign Y = ~(X & ~Q1);

endmodule

