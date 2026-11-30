`timescale 1ns/1ps

module seq_detector (
		     input wire	clk,
		     input wire	rst_n,
		     input wire	x,
		     output reg	y
		     );

  reg prev_x;
  reg valid;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      prev_x <= 1'b0;
      valid  <= 1'b0;
      y      <= 1'b0;
    end
    else begin
      y      <= valid & ~(prev_x ^ x);
      prev_x <= x;
      valid  <= 1'b1;
    end
  end

endmodule
