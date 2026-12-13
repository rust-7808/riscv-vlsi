// alu_tb.sv - Self-checking testbench for alu.sv
// Part 1: directed tests with hand-computed expected values (independent check)
// Part 2: random tests compared against a reference function

`timescale 1ns/1ps

module alu_tb;

  localparam int WIDTH = 32;

  logic [WIDTH-1:0] a, b, result;
  logic [3:0]       alu_op;
  logic             zero;

  int tests  = 0;
  int errors = 0;

  alu #(.WIDTH(WIDTH)) dut (
    .a      (a),
    .b      (b),
    .alu_op (alu_op),
    .result (result),
    .zero   (zero)
  );

  // Reference model for the random tests
  function automatic logic [WIDTH-1:0] ref_alu(
    input logic [WIDTH-1:0] x,
    input logic [WIDTH-1:0] y,
    input logic [3:0]       op
  );
    case (op)
      4'd0:    ref_alu = x + y;
      4'd1:    ref_alu = x - y;
      4'd2:    ref_alu = x & y;
      4'd3:    ref_alu = x | y;
      4'd4:    ref_alu = x ^ y;
      4'd5:    ref_alu = x << y[4:0];
      4'd6:    ref_alu = x >> y[4:0];
      4'd7:    ref_alu = $signed(x) >>> y[4:0];
      4'd8:    ref_alu = ($signed(x) < $signed(y)) ? 32'd1 : 32'd0;
      4'd9:    ref_alu = (x < y) ? 32'd1 : 32'd0;
      default: ref_alu = '0;
    endcase
  endfunction

  // Apply inputs, wait, compare result and zero flag
  task automatic check(
    input logic [WIDTH-1:0] x,
    input logic [WIDTH-1:0] y,
    input logic [3:0]       op,
    input logic [WIDTH-1:0] expected
  );
    a = x; b = y; alu_op = op;
    #1;
    tests++;
    if (result !== expected || zero !== (expected == '0)) begin
      errors++;
      $display("FAIL: op=%0d a=%h b=%h got=%h expected=%h zero=%b",
               op, x, y, result, expected, zero);
    end
  endtask

  initial begin
    $dumpfile("alu.vcd");
    $dumpvars(0, alu_tb);

    // ---------- Directed tests (expected values computed by hand) ----------
    check(32'd5,        32'd3,        4'd0, 32'd8);          // ADD
    check(32'hFFFFFFFF, 32'd1,        4'd0, 32'd0);          // ADD overflow wraps, zero flag = 1
    check(32'd3,        32'd5,        4'd1, 32'hFFFFFFFE);   // SUB negative result
    check(32'd7,        32'd7,        4'd1, 32'd0);          // SUB equal -> zero
    check(32'hF0F0F0F0, 32'h0FF00FF0, 4'd2, 32'h00F000F0);   // AND
    check(32'hF0F0F0F0, 32'h0FF00FF0, 4'd3, 32'hFFF0FFF0);   // OR
    check(32'hF0F0F0F0, 32'h0FF00FF0, 4'd4, 32'hFF00FF00);   // XOR
    check(32'd1,        32'd4,        4'd5, 32'd16);         // SLL
    check(32'h80000000, 32'd4,        4'd6, 32'h08000000);   // SRL (zero fill)
    check(32'h80000000, 32'd4,        4'd7, 32'hF8000000);   // SRA (sign fill)
    check(32'hFFFFFFFF, 32'd1,        4'd8, 32'd1);          // SLT: -1 < 1
    check(32'hFFFFFFFF, 32'd1,        4'd9, 32'd0);          // SLTU: big unsigned > 1
    check(32'd10,       32'd3,        4'd15, 32'd0);         // undefined op -> 0

    // ---------- Random tests ----------
    for (int i = 0; i < 1000; i++) begin
      for (int op = 0; op <= 9; op++) begin
        logic [WIDTH-1:0] ra, rb;
        ra = $urandom;
        rb = $urandom;
        check(ra, rb, op[3:0], ref_alu(ra, rb, op[3:0]));
      end
    end

    // ---------- Summary ----------
    $display("--------------------------------------------");
    $display("Tests run: %0d   Errors: %0d", tests, errors);
    if (errors == 0) $display("RESULT: PASS");
    else             $display("RESULT: FAIL");
    $display("--------------------------------------------");
    $finish;
  end

endmodule
