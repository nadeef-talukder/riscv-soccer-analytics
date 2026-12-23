module cpu_memory_tb;

    logic clk;
    logic reset;

    logic [31:0] pc_out;
    logic [31:0] instr;
    logic [31:0] alu_result;

    cpu #(
        .INIT_FILE("asm/test_memory.hex")
    ) dut (
        .clk(clk),
        .reset(reset),
        .pc_out(pc_out),
        .instr(instr),
        .alu_result(alu_result)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task step;
        @(posedge clk);
        #1;
    endtask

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

    task check_mem(
        input logic [5:0] index,
        input logic [31:0] expected
    );
        if (dut.u_dmem.mem[index] === expected)
            $display("PASS: mem[%0d] = %0d",
                     index, expected);
        else
            $fatal(1,
                "FAIL: mem[%0d] expected=%h got=%h",
                index, expected,
                dut.u_dmem.mem[index]);
    endtask

    initial begin

        $dumpfile("cpu_memory_tb.vcd");
        $dumpvars(0, cpu_memory_tb);

        // Reset processor
        reset = 1;

        @(posedge clk);
        #1;

        if (pc_out !== 32'd0)
            $fatal(1, "FAIL: PC reset");

        // Release reset on falling edge
        @(negedge clk);
        reset = 0;
        #1;

        // Debug first instruction before execution
        $display("DEBUG: time=%0t", $time);

        $display("DEBUG: reset=%b pc=%h instr=%h",
                 reset, pc_out, instr);

        $display("DEBUG: reg_write=%b reg_we=%b rd=%d",
                 dut.reg_write, dut.reg_we, dut.rd);

        $display("DEBUG: imm=%h alu=%h writeback=%h",
                 dut.imm_out, alu_result, dut.writeback);

        // Verify first instruction was fetched
        if (instr !== 32'h01400093)
            $fatal(1, "FAIL: First instruction fetch");

        // ADDI x1, x0, 20
        step();
        check_reg(5'd1, 32'd20);

        // ADDI x2, x0, 100
        step();
        check_reg(5'd2, 32'd100);

        // SW x2, 4(x1)
        step();
        check_mem(6'd6, 32'd100);

        // LW x3, 4(x1)
        step();
        check_reg(5'd3, 32'd100);

        // ADDI x4, x3, -20
        step();
        check_reg(5'd4, 32'd80);

        // SW x4, 8(x1)
        step();
        check_mem(6'd7, 32'd80);

        // LW x5, 8(x1)
        step();
        check_reg(5'd5, 32'd80);

        // AND x6, x3, x5
        step();
        check_reg(5'd6, 32'd64);

        // OR x7, x3, x5
        step();
        check_reg(5'd7, 32'd116);

        // Verify final register state
        check_reg(5'd1, 32'd20);
        check_reg(5'd2, 32'd100);
        check_reg(5'd3, 32'd100);
        check_reg(5'd4, 32'd80);
        check_reg(5'd5, 32'd80);
        check_reg(5'd6, 32'd64);
        check_reg(5'd7, 32'd116);

        // Verify memory retention
        check_mem(6'd6, 32'd100);
        check_mem(6'd7, 32'd80);

        // Verify final PC
        if (pc_out !== 32'd36)
            $fatal(1, "FAIL: Final PC");

        $display("ALL CPU MEMORY TESTS PASSED");
        $finish;

    end

endmodule