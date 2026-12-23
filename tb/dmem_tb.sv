module dmem_tb;

    logic clk;
    logic we;
    logic [31:0] addr;
    logic [31:0] wd;
    logic [31:0] rd;
    logic valid_addr;

    dmem dut (
        .clk(clk),
        .we(we),
        .addr(addr),
        .wd(wd),
        .rd(rd),
        .valid_addr(valid_addr)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task write_mem(
        input logic [31:0] test_addr,
        input logic [31:0] test_data,
        input logic enable
    );
        @(negedge clk);

        addr = test_addr;
        wd = test_data;
        we = enable;

        @(posedge clk);
        #1;

        we = 0;
    endtask

    task check(
        input logic [31:0] test_addr,
        input logic [31:0] expected,
        input logic expected_valid
    );
        addr = test_addr;
        #1;

        if (rd === expected &&
            valid_addr === expected_valid)
            $display("PASS: addr=%h data=%h valid=%b",
                     addr, rd, valid_addr);
        else
            $fatal(1,
                "FAIL: addr=%h expected=%h got=%h valid=%b expected_valid=%b",
                addr, expected, rd,
                valid_addr, expected_valid);
    endtask

    initial begin

        we = 0;
        addr = 0;
        wd = 0;

        // Normal writes and reads
        write_mem(32'd20, 32'd100, 1'b1);
        check(32'd20, 32'd100, 1'b1);

        write_mem(32'd24, 32'd200, 1'b1);
        check(32'd24, 32'd200, 1'b1);

        // Data retention
        check(32'd20, 32'd100, 1'b1);

        // Overwriting
        write_mem(32'd20, 32'd50, 1'b1);
        check(32'd20, 32'd50, 1'b1);

        // Disabled writing
        write_mem(32'd20, 32'd999, 1'b0);
        check(32'd20, 32'd50, 1'b1);

        // Boundary addresses
        write_mem(32'd0, 32'd111, 1'b1);
        check(32'd0, 32'd111, 1'b1);

        write_mem(32'd252, 32'd222, 1'b1);
        check(32'd252, 32'd222, 1'b1);

        // Out-of-range protection
        write_mem(32'd256, 32'd999, 1'b1);
        check(32'd256, 32'd0, 1'b0);
        check(32'd0, 32'd111, 1'b1);

        // Alignment protection
        write_mem(32'd21, 32'd999, 1'b1);
        check(32'd21, 32'd0, 1'b0);
        check(32'd20, 32'd50, 1'b1);

        // Large invalid address
        check(32'hFFFFFFFF, 32'd0, 1'b0);

        // Synchronous write verification
        @(negedge clk);
        addr = 32'd20;
        wd = 32'd300;
        we = 1;

        check(32'd20, 32'd50, 1'b1);

        @(posedge clk);
        #1;
        we = 0;

        check(32'd20, 32'd300, 1'b1);

        // Asynchronous read verification
        @(negedge clk);
        check(32'd20, 32'd300, 1'b1);
        check(32'd24, 32'd200, 1'b1);

        $display("ALL DATA MEMORY TESTS PASSED");
        $finish;

    end

endmodule
