module mac (
    input  logic               clk_i,
    input  logic               rst_ni,
    input  logic               en_i,
    input  logic signed [ 7:0] a_i,
    input  logic signed [ 7:0] b_i,
    output logic signed [31:0] acc_o
);

  logic signed [15:0] product;
  logic signed [31:0] product_ext;

  assign product = a_i * b_i;
  assign product_ext = {{16{product[15]}}, product};

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      acc_o <= '0;
    end else if (en_i) begin
      acc_o <= acc_o + product_ext;
    end
  end

endmodule
