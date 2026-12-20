module alu_tb;
    logic [31:0] a;
    logic [31:0] b;
    logic [2:0] alu_op;
    logic [31:0] result;
    logic zero;

    alu dut (
        .a(a),
        .b(b),
        .alu_op(alu_op),
        .result(result),
        .zero(zero)
    );

    task check(
        input logic [31:0] test_a,
        input logic [31:0] test_b,
        input logic [2:0] op,
        input logic [31:0] expected,
        input logic expected_zero
);
        a = test_a;
        b = test_b;
        alu_op = op;

        #10;

        if (result === expected && zero === expected_zero)
            $display("PASS");
        else
            $fatal(1, "FAIL: op=%b expected=%h got=%h expected_zero=%b got_zero=%b",
            op, expected, result, expected_zero, zero);
    endtask

    initial begin
        check(32'd12, 32'd5, 3'b000, 32'd17, 1'b0);
        check(32'd12, 32'd5, 3'b001, 32'd7, 1'b0);
        check(32'd12, 32'd5, 3'b010, 32'd4, 1'b0);
        check(32'd12, 32'd5, 3'b011, 32'd13, 1'b0);
        check(32'd7, 32'd7, 3'b001, 32'd0, 1'b1);
        check(32'd0, 32'd0, 3'b000, 32'd0, 1'b1);
        check(32'd5, 32'd12, 3'b001, 32'hFFFFFFF9, 1'b0);
        check(32'hFFFFFFFF, 32'd1, 3'b000, 32'd0, 1'b1);
        check(32'hFFFFFFFF, 32'd0, 3'b010, 32'd0, 1'b1);
        check(32'hFFFFFFFF, 32'd0, 3'b011, 32'hFFFFFFFF, 1'b0);
        check(32'd12, 32'd5, 3'b100, 32'd0, 1'b1);

        $finish;
    end
endmodule

    