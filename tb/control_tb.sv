module control_tb;

    logic [31:0] instr;
    logic [2:0] alu_op;
    logic alu_src;
    logic reg_write;

    control dut (
        .instr(instr),
        .alu_op(alu_op),
        .alu_src(alu_src),
        .reg_write(reg_write)
    );

    task check(
        input logic [31:0] test_instr,
        input logic [2:0] expected_op,
        input logic expected_src,
        input logic expected_write
    );

        instr = test_instr;

        #10;

        if (alu_op === expected_op &&
            alu_src === expected_src &&
            reg_write === expected_write)

            $display("PASS: instr=%h", instr);

        else
            $fatal(1,
                "FAIL: instr=%h op=%b/%b src=%b/%b write=%b/%b",
                instr,
                alu_op, expected_op,
                alu_src, expected_src,
                reg_write, expected_write
            );

    endtask

    initial begin

        check(32'h001101B3, 3'b000, 1'b0, 1'b1);
        check(32'h40118233, 3'b001, 1'b0, 1'b1);
        check(32'h0020F1B3, 3'b010, 1'b0, 1'b1);
        check(32'h0020E1B3, 3'b011, 1'b0, 1'b1);
        check(32'h00500093, 3'b000, 1'b1, 1'b1);
        check(32'hFFB00093, 3'b000, 1'b1, 1'b1);
        check(32'hFFFFFFFF, 3'b000, 1'b0, 1'b0);
        check(32'h0020C1B3, 3'b000, 1'b0, 1'b0);
        check(32'h022081B3, 3'b000, 1'b0, 1'b0);

        $finish;

    end

endmodule
