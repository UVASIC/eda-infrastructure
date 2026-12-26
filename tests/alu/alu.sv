module alu import std_param::*; (
  input logic [WIDTH-1:0] input1,
  input logic [WIDTH-1:0] input2,
  input logic [2:0] sel,
  output logic [WIDTH-1:0] result,
  output logic cout
);

  logic [WIDTH-1:0] sum_result;
  logic sum_cout;
  
  ripple_carry_adder sum_inst(
    .a(input1),
	 .b(input2),
	 .cin(1'b0),
	 .sum(sum_result),
	 .cout(sum_cout)
  );
  
  logic [WIDTH-1:0] sub_result;
  logic sub_cout;
  
  ripple_carry_adder sub_inst(
    .a(input1),
	 .b(~input2),
	 .cin(1'b1),
	 .sum(sub_result),
	 .cout(sub_cout)
  );
  
  wire [WIDTH-1:0] and_result = input1 & input2;
  wire and_cout = 1'b0;

  wire [WIDTH-1:0] or_result = input1 | input2;
  wire or_cout = 1'b0;
  
  wire [WIDTH-1:0] xor_result = input1 ^ input2;
  wire xor_cout = 1'b0;
  
  wire [WIDTH-1:0] not_result = ~input1;
  wire not_cout = 1'b0;
  
  wire [WIDTH-1:0] lsl_result = {input1[WIDTH-2:0], 1'b0};
  wire lsl_cout = input1[WIDTH-1];
  
  wire [WIDTH-1:0] rsl_result = {input1[WIDTH-1], input1[WIDTH-1:1]};
  wire rsl_cout = 1'b0;

  always_comb begin
    case (sel)
	   3'b000: begin
		  result = sum_result;
		  cout = sum_cout;
		end
		3'b001: begin
		  result = sub_result;
		  cout = sub_cout;
		end
		3'b010: begin
		  result = and_result;
		  cout = and_cout;
		end
		3'b011: begin
		  result = or_result;
		  cout = or_cout;
		end
		3'b100: begin
		  result = xor_result;
		  cout = xor_cout;
		end
		3'b101: begin
		  result = not_result;
		  cout = not_cout;
		end
		3'b110: begin
		  result = lsl_result;
		  cout = lsl_cout;
		end
		3'b111: begin
		  result = rsl_result;
		  cout = rsl_cout;
		end
		default: begin
		  result = 10;
		  cout = 1;
		end
	 endcase
  end

endmodule
