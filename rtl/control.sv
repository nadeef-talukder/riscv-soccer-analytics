module control (
    input  logic [31:0] instr,
    output logic [2:0]  alu_op,
    output logic        alu_src,
    output logic        reg_write,
    output logic        mem_write,
    output logic        mem_to_reg
);

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    assign opcode = instr[6:0];
    assign funct3 = instr[14:12];
    assign funct7 = instr[31:25];

    always_comb begin

        // Default control signals
        alu_op     = 3'b000;
        alu_src    = 1'b0;
        reg_write  = 1'b0;
        mem_write  = 1'b0;
        mem_to_reg = 1'b0;

        case (opcode)

            // R-type instructions
            7'b0110011: begin
                case (funct3)

                    3'b000: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = 3'b000;
                            reg_write = 1'b1;
                        end
                        else if (funct7 == 7'b0100000) begin
                            alu_op = 3'b001;
                            reg_write = 1'b1;
                        end
                    end

                    3'b111: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = 3'b010;
                            reg_write = 1'b1;
                        end
                    end

                    3'b110: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = 3'b011;
                            reg_write = 1'b1;
                        end
                    end

                    default: begin end

                endcase
            end

            // ADDI
            7'b0010011: begin
                if (funct3 == 3'b000) begin
                    alu_op    = 3'b000;
                    alu_src   = 1'b1;
                    reg_write = 1'b1;
                end
            end

            // LW
            7'b0000011: begin
                if (funct3 == 3'b010) begin
                    alu_op     = 3'b000;
                    alu_src    = 1'b1;
                    reg_write  = 1'b1;
                    mem_to_reg = 1'b1;
                end
            end

            // SW
            7'b0100011: begin
                if (funct3 == 3'b010) begin
                    alu_op    = 3'b000;
                    alu_src   = 1'b1;
                    mem_write = 1'b1;
                end
            end

            default: begin end

        endcase
    end

endmodule
