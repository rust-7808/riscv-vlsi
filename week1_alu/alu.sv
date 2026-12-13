// alu.sv - Parameterized ALU (RV32I-style operations)
// Week 1 of the RISC-V project. Reused later inside the CPU datapath.

module alu #(
  parameter int WIDTH = 32
) (
  input  logic [WIDTH-1:0] a,
  input  logic [WIDTH-1:0] b,
  input  logic [3:0]       alu_op,
  output logic [WIDTH-1:0] result,
  output logic             zero      // 1 when result == 0 (used for branches later)
);

  // Operation codes
  localparam logic [3:0] ALU_ADD  = 4'd0;
  localparam logic [3:0] ALU_SUB  = 4'd1;
  localparam logic [3:0] ALU_AND  = 4'd2;
  localparam logic [3:0] ALU_OR   = 4'd3;
  localparam logic [3:0] ALU_XOR  = 4'd4;
  localparam logic [3:0] ALU_SLL  = 4'd5;  // shift left logical
  localparam logic [3:0] ALU_SRL  = 4'd6;  // shift right logical
  localparam logic [3:0] ALU_SRA  = 4'd7;  // shift right arithmetic
  localparam logic [3:0] ALU_SLT  = 4'd8;  // set if less than (signed)
  localparam logic [3:0] ALU_SLTU = 4'd9;  // set if less than (unsigned)

  // Only the low log2(WIDTH) bits of b are used as the shift amount
  localparam int SHW = $clog2(WIDTH);
  logic [SHW-1:0] shamt;
  assign shamt = b[SHW-1:0];

  always_comb begin
    case (alu_op)
      ALU_ADD:  result = a + b;
      ALU_SUB:  result = a - b;
      ALU_AND:  result = a & b;
      ALU_OR:   result = a | b;
      ALU_XOR:  result = a ^ b;
      ALU_SLL:  result = a << shamt;
      ALU_SRL:  result = a >> shamt;
      ALU_SRA:  result = $signed(a) >>> shamt;
      ALU_SLT:  result = {{(WIDTH-1){1'b0}}, ($signed(a) < $signed(b))};
      ALU_SLTU: result = {{(WIDTH-1){1'b0}}, (a < b)};
      default:  result = '0;
    endcase
  end

  assign zero = (result == '0);

endmodule
