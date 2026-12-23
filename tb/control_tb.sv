module control_tb;

    logic [31:0] instr;
    logic [2:0] alu_op;
    logic alu_src;
    logic reg_write;
    logic mem_write;
    logic mem_to_reg;

    control dut (
        .instr(instr),
        .alu_op(alu_op),
        .alu_src(alu_src),
        .reg_write(reg_write),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg)
    );

    task check(
        input logic [31:0] test_instr,
        input logic [2:0] expected_op,
        input logic expected_src,
        input logic expected_reg_write,
        input logic expected_mem_write,
        input logic expected_mem_to_reg
    );

        instr = test_instr;
        #10;

        if (alu_op === expected_op &&
            alu_src === expected_src &&
            reg_write === expected_reg_write &&
            mem_write === expected_mem_write &&
            mem_to_reg === expected_mem_to_reg)

            $display("PASS: instr=%h", instr);

        else
            $fatal(1,
                "FAIL: instr=%h op=%b/%b src=%b/%b reg_write=%b/%b mem_write=%b/%b mem_to_reg=%b/%b",
                instr,
                alu_op, expected_op,
                alu_src, expected_src,
                reg_write, expected_reg_write,
                mem_write, expected_mem_write,
                mem_to_reg, expected_mem_to_reg);

    endtask

    initial begin

        // Arithmetic regression tests
        //                         op    src rw mw mr
        check(32'h001101B3, 3'b000, 0, 1, 0, 0); // ADD
        check(32'h40118233, 3'b001, 0, 1, 0, 0); // SUB
        check(32'h0020F1B3, 3'b010, 0, 1, 0, 0); // AND
        check(32'h0020E1B3, 3'b011, 0, 1, 0, 0); // OR
        check(32'h00500093, 3'b000, 1, 1, 0, 0); // ADDI
        check(32'hFFB00093, 3'b000, 1, 1, 0, 0); // Negative ADDI

        // Load and store tests
        check(32'h0040A183, 3'b000, 1, 1, 0, 1); // LW
        check(32'hFFC0A183, 3'b000, 1, 1, 0, 1); // Negative LW
        check(32'h0020A223, 3'b000, 1, 0, 1, 0); // SW
        check(32'hFE20AE23, 3'b000, 1, 0, 1, 0); // Negative SW

        // Unsupported instructions
        check(32'hFFFFFFFF, 3'b000, 0, 0, 0, 0); // Invalid
        check(32'h0020C1B3, 3'b000, 0, 0, 0, 0); // XOR
        check(32'h022081B3, 3'b000, 0, 0, 0, 0); // MUL
        check(32'h00408183, 3'b000, 0, 0, 0, 0); // LB
        check(32'h00208223, 3'b000, 0, 0, 0, 0); // SB

        // Control signal transition tests
        check(32'h0020A223, 3'b000, 1, 0, 1, 0); // SW
        check(32'h001101B3, 3'b000, 0, 1, 0, 0); // ADD
        check(32'h0040A183, 3'b000, 1, 1, 0, 1); // LW
        check(32'h00500093, 3'b000, 1, 1, 0, 0); // ADDI
        check(32'h0020A223, 3'b000, 1, 0, 1, 0); // SW
        check(32'h0040A183, 3'b000, 1, 1, 0, 1); // LW

        $display("ALL CONTROL TESTS PASSED");
        $finish;

    end

endmodule
