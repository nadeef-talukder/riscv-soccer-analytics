module cpu #(
    parameter INIT_FILE = "asm/test_basic.hex"
)(
    input logic clk,
    input logic reset,

    output logic [31:0] pc_out,
    output logic [31:0] instr,
    output logic [31:0] alu_result
);

    // Register addresses
    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [4:0] rd;

    // Control signals
    logic [2:0] alu_op;
    logic alu_src;
    logic reg_write;
    logic mem_write;
    logic mem_to_reg;

    // Datapath signals
    logic [31:0] rd1;
    logic [31:0] rd2;
    logic [31:0] imm_out;
    logic [31:0] alu_b;
    logic [31:0] mem_data;
    logic [31:0] writeback;

    logic zero;
    logic valid_addr;
    logic reg_we;

    // Extract register addresses
    assign rs1 = instr[19:15];
    assign rs2 = instr[24:20];
    assign rd  = instr[11:7];

    // Program Counter
    pc u_pc (
        .clk(clk),
        .reset(reset),
        .pc_out(pc_out)
    );

    // Instruction Memory
    imem #(
        .INIT_FILE(INIT_FILE)
    ) u_imem (
        .addr(pc_out),
        .instr(instr)
    );

    // Control Unit
    control u_control (
        .instr(instr),
        .alu_op(alu_op),
        .alu_src(alu_src),
        .reg_write(reg_write),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg)
    );

    // Register File
    regfile u_regfile (
        .clk(clk),
        .we(reg_we),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wd(writeback),
        .rd1(rd1),
        .rd2(rd2)
    );

    // Immediate Generator
    immgen u_immgen (
        .instr(instr),
        .imm_out(imm_out)
    );

    // ALU operand multiplexer
    assign alu_b = alu_src ? imm_out : rd2;

    // ALU
    alu u_alu (
        .a(rd1),
        .b(alu_b),
        .alu_op(alu_op),
        .result(alu_result),
        .zero(zero)
    );

    // Data Memory
    dmem u_dmem (
        .clk(clk),
        .we(mem_write && !reset),
        .addr(alu_result),
        .wd(rd2),
        .rd(mem_data),
        .valid_addr(valid_addr)
    );

    // Writeback multiplexer
    assign writeback = mem_to_reg
                     ? mem_data
                     : alu_result;

    // Prevent invalid loads and writes during reset
    assign reg_we = reg_write &&
                    !reset &&
                    (!mem_to_reg || valid_addr);

endmodule
