module check_valid(
  input logic Up,
  input logic Down,
  output logic valid_move
);

always_comb begin
  if ((Up & Down) || !(Up | Down))
    valid_move = 1'b0;
  else
    valid_move = 1'b1;
end

endmodule
