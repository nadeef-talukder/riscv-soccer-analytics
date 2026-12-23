module immgen (
    input logic [31:0] instr,
    output logic [31:0] imm_out
);

    always_comb begin
        case (instr[6:0])

            // I-type: ADDI and loads
            7'b0010011, 7'b0000011:
                imm_out = {{20{instr[31]}},
                           instr[31:20]};

            // S-type: stores
            7'b0100011:
                imm_out = {{20{instr[31]}},
                           instr[31:25],
                           instr[11:7]};

            default:
                imm_out = 32'd0;

        endcase
    end

endmodule
