module core (
    input logic clk,
    input logic reset,
    output logic [31:0] dbg_pc,      // observable outputs so synthesis keeps the logic
    output logic [31:0] dbg_result
);

    // ---------------- signals ----------------
    logic [31:0] pc, pc_next, pc_plus4, pc_target;
    logic [31:0] instr, imm, rd1, rd2;
    logic [31:0] alu_a, alu_b, alu_result, mem_rdata, result;
    logic        zero, take, branch_taken;

    // control signals
    logic        reg_write, alu_src_b, mem_write, branch, jump, jalr;
    logic [2:0]  imm_src;
    logic [1:0]  alu_src_a, result_src;
    logic [3:0]  alu_ctrl;

    // ---------------- program counter ----------------
    always_ff @(posedge clk) begin
        if (reset) pc <= 32'b0;
        else       pc <= pc_next;
    end

    assign pc_plus4  = pc + 32'd4;
    assign pc_target = pc + imm;                    // branch and JAL target

    // ---------------- fetch and decode ----------------
    imem u_imem (.pc(pc), .instr(instr));

    control_unit u_ctrl (
        .opcode(instr[6:0]), .funct3(instr[14:12]), .funct7_5(instr[30]),
        .reg_write(reg_write), .imm_src(imm_src), .alu_src_a(alu_src_a), .alu_src_b(alu_src_b),
        .alu_ctrl(alu_ctrl), .mem_write(mem_write), .result_src(result_src),
        .branch(branch), .jump(jump), .jalr(jalr)
    );

    regfile u_rf (
        .clk(clk), .we(reg_write),
        .rs1(instr[19:15]), .rs2(instr[24:20]), .rd(instr[11:7]),
        .wd(result), .rd1(rd1), .rd2(rd2)
    );

    immgen u_imm (.instr(instr), .imm_src(imm_src), .imm(imm));

    // ---------------- execute ----------------
    assign alu_a = (alu_src_a == 2'b00) ? rd1 :
                   (alu_src_a == 2'b01) ? pc  : 32'b0;
    assign alu_b = alu_src_b ? imm : rd2;

    alu u_alu (.a(alu_a), .b(alu_b), .alu_ctrl(alu_ctrl), .result(alu_result), .zero(zero));

    // branch decision: funct3 says which comparison counts as "taken"
    always_comb begin
        case (instr[14:12])
            3'b000:  take = zero;              // BEQ
            3'b001:  take = ~zero;             // BNE
            3'b100:  take = alu_result[0];     // BLT
            3'b101:  take = ~alu_result[0];    // BGE
            3'b110:  take = alu_result[0];     // BLTU
            3'b111:  take = ~alu_result[0];    // BGEU
            default: take = 1'b0;
        endcase
    end
    assign branch_taken = branch & take;

    // ---------------- memory and write-back ----------------
    dmem u_dmem (
        .clk(clk), .we(mem_write), .funct3(instr[14:12]),
        .addr(alu_result), .wdata(rd2), .rdata(mem_rdata)
    );

    always_comb begin
        case (result_src)
            2'b00:   result = alu_result;
            2'b01:   result = mem_rdata;
            2'b10:   result = pc_plus4;
            default: result = alu_result;
        endcase
    end

    // ---------------- next PC ----------------
    assign pc_next = jalr                    ? {alu_result[31:1], 1'b0} :   // JALR: (rs1 + imm), bit 0 cleared
                     (jump | branch_taken)   ? pc_target :                  // JAL or taken branch
                                               pc_plus4;

    assign dbg_pc     = pc;
    assign dbg_result = result;

endmodule
