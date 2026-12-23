module immgen_tb;

    logic [31:0] instr;
    logic [31:0] imm_out;

    immgen dut (
        .instr(instr),
        .imm_out(imm_out)
    );

    task check(
        input logic [31:0] test_instr,
        input logic [31:0] expected
    );
        instr = test_instr;
        #10;

        if (imm_out === expected)
            $display("PASS: instr=%h immediate=%0d",
                     instr, $signed(imm_out));
        else
            $fatal(1,
                "FAIL: instr=%h expected=%h got=%h",
                instr, expected, imm_out);
    endtask

    initial begin

        // Original ADDI regression tests
        check(32'h00500093, 32'h00000005);
        check(32'hFFB00093, 32'hFFFFFFFB);
        check(32'h00000093, 32'h00000000);
        check(32'h7FF00093, 32'h000007FF);
        check(32'h80000093, 32'hFFFFF800);
        check(32'hFFF00093, 32'hFFFFFFFF);

        // LW tests
        check(32'h0040A183, 32'd4);
        check(32'hFFC0A183, 32'hFFFFFFFC);

        // SW tests
        check(32'h0020A223, 32'd4);
        check(32'h0220A223, 32'd36);
        check(32'hFE20AE23, 32'hFFFFFFFC);
        check(32'h0020A023, 32'd0);
        check(32'h7E20AFA3, 32'd2047);
        check(32'h8020A023, 32'hFFFFF800);

        // Instructions without supported immediates
        check(32'h002081B3, 32'd0);
        check(32'hFFFFFFFF, 32'd0);

        $display("ALL IMMGEN TESTS PASSED");
        $finish;

    end

endmodule
