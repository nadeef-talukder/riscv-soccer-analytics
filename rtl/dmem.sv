module dmem (
    input logic clk,
    input logic we,
    input logic [31:0] addr,
    input logic [31:0] wd,
    output logic [31:0] rd,
    output logic valid_addr
);

    logic [31:0] mem [0:63];

    assign valid_addr = (addr < 32'd256) &&
                        (addr[1:0] == 2'b00);

    always_ff @(posedge clk) begin
        if (we && valid_addr)
            mem[addr[7:2]] <= wd;
    end

    assign rd = valid_addr ? mem[addr[7:2]] : 32'd0;

endmodule
