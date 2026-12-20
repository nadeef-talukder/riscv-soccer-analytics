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
            $display("PASS");
        else
            $fatal(1, "FAIL: instr=%b expected=%h got=%h",
            instr, expected, imm_out);
    endtask

    initial begin
        check(32'h00500093, 32'h00000005);
        check(32'hffb00093, 32'hfffffffb);
        check(32'h00000093, 32'h00000000);
        check(32'h7ff00093, 32'h000007ff);
        check(32'h80000093, 32'hfffff800);
        check(32'hfff00093, 32'hffffffff);

        $finish;
    end
endmodule

    