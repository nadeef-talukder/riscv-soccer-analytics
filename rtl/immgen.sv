module immgen (
    input logic [31:0] instr,
    output logic [31:0] imm_out
);

    assign imm_out = {20'b0, instr[31:20]};
endmodule    
