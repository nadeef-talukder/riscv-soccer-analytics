module cpu_tb;

    logic clk;
    logic reset;

    logic [31:0] pc_out;
    logic [31:0] instr;
    logic [31:0] alu_result;

    cpu #(
        .INIT_FILE("asm/test_basic.hex")
    ) dut (
        .clk(clk),
        .reset(reset),
        .pc_out(pc_out),
        .instr(instr),
        .alu_result(alu_result)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    // Check instruction execution
    task check_instruction(
        input logic [31:0] expected_pc,
        input logic [31:0] expected_instr,
        input logic [31:0] expected_result
    );

        if (pc_out === expected_pc &&
            instr === expected_instr &&
            alu_result === expected_result)

            $display("PASS: PC=%0d instr=%h result=%0d",
                     pc_out, instr, alu_result);

        else
            $fatal(1,
                "FAIL: PC=%0d/%0d instr=%h/%h result=%h/%h",
                pc_out, expected_pc,
                instr, expected_instr,
                alu_result, expected_result);

    endtask

    // Check register contents
    task check_reg(
        input logic [4:0] reg_addr,
        input logic [31:0] expected
    );

        if (dut.u_regfile.bank[reg_addr] === expected)
            $display("PASS: x%0d = %0d",
                     reg_addr, expected);

        else
            $fatal(1,
                "FAIL: x%0d expected=%h got=%h",
                reg_addr, expected,
                dut.u_regfile.bank[reg_addr]);

    endtask

    initial begin

        $dumpfile("cpu_tb.vcd");
        $dumpvars(0, cpu_tb);

        // Reset processor
        reset = 1;
        @(posedge clk);
        #1;

        if (pc_out !== 32'd0)
            $fatal(1, "FAIL: PC reset");

        // Release reset
        @(negedge clk);
        reset = 0;
        #1;

        // Instruction 1: ADDI x1, x0, 5
        check_instruction(32'd0, 32'h00500093, 32'd5);

        @(posedge clk);
        #1;
        check_reg(5'd1, 32'd5);

        // Instruction 2: ADDI x2, x0, 7
        check_instruction(32'd4, 32'h00700113, 32'd7);

        @(posedge clk);
        #1;
        check_reg(5'd2, 32'd7);

        // Instruction 3: ADD x3, x2, x1
        check_instruction(32'd8, 32'h001101B3, 32'd12);

        @(posedge clk);
        #1;
        check_reg(5'd3, 32'd12);

        // Instruction 4: SUB x4, x3, x1
        check_instruction(32'd12, 32'h40118233, 32'd7);

        @(posedge clk);
        #1;
        check_reg(5'd4, 32'd7);

        // Verify final processor state
        check_reg(5'd1, 32'd5);
        check_reg(5'd2, 32'd7);
        check_reg(5'd3, 32'd12);
        check_reg(5'd4, 32'd7);

        if (pc_out !== 32'd16)
            $fatal(1, "FAIL: Final PC");

        $display("ALL CPU BASIC TESTS PASSED");
        $finish;

    end

endmodule
