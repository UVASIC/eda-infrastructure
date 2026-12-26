module ripple_carry_adder import std_param::*; (
  input logic [WIDTH-1:0] a,
  input logic [WIDTH-1:0] b,
  input logic cin,
  output logic [WIDTH-1:0] sum,
  output logic cout
);

  wire [WIDTH:0] carrier;
  
  assign carrier[0] = cin;
  assign cout = carrier[WIDTH];

  genvar i;
  generate
    for(i = 0; i < WIDTH; i++) begin : gen_fa
	   full_adder fa_inst(
		  .a(a[i]),
		  .b(b[i]),
		  .cin(carrier[i]),
		  .sum(sum[i]),
		  .cout(carrier[i+1])
		);
	 end
  endgenerate

endmodule
