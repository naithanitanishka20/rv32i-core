module control_unit (
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic       funct7_5,     // instr[30]: tells ADD/SUB and SRL/SRA apart
    output logic       reg_write,
    output logic [2:0] imm_src,
    output logic [1:0] alu_src_a,    // 00 = rs1, 01 = PC, 10 = zero
    output logic       alu_src_b,    // 0 = rs2, 1 = immediate
    output logic [3:0] alu_ctrl,
    output logic       mem_write,
    output logic [1:0] result_src,   // 00 = ALU, 01 = memory, 10 = PC+4
    output logic       branch,
    output logic       jump,         // JAL
    output logic       jalr          // JALR
);

    always_comb begin
        // defaults: an unknown instruction does nothing
        reg_write  = 1'b0;
        imm_src    = 3'b000;
        alu_src_a  = 2'b00;
        alu_src_b  = 1'b0;
        alu_ctrl   = 4'b0000;
        mem_write  = 1'b0;
        result_src = 2'b00;
        branch     = 1'b0;
        jump       = 1'b0;
        jalr       = 1'b0;

        case (opcode)
            7'b0110011: begin                                   // R-type
                reg_write = 1'b1;
                case (funct3)
                    3'b000: alu_ctrl = funct7_5 ? 4'b0001 : 4'b0000;   // SUB / ADD
                    3'b001: alu_ctrl = 4'b0101;                        // SLL
                    3'b010: alu_ctrl = 4'b1000;                        // SLT
                    3'b011: alu_ctrl = 4'b1001;                        // SLTU
                    3'b100: alu_ctrl = 4'b0100;                        // XOR
                    3'b101: alu_ctrl = funct7_5 ? 4'b0111 : 4'b0110;   // SRA / SRL
                    3'b110: alu_ctrl = 4'b0011;                        // OR
                    3'b111: alu_ctrl = 4'b0010;                        // AND
                endcase
            end

            7'b0010011: begin                                   // I-type ALU
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                case (funct3)
                    3'b000: alu_ctrl = 4'b0000;                        // ADDI (never subtracts)
                    3'b001: alu_ctrl = 4'b0101;                        // SLLI
                    3'b010: alu_ctrl = 4'b1000;                        // SLTI
                    3'b011: alu_ctrl = 4'b1001;                        // SLTIU
                    3'b100: alu_ctrl = 4'b0100;                        // XORI
                    3'b101: alu_ctrl = funct7_5 ? 4'b0111 : 4'b0110;   // SRAI / SRLI
                    3'b110: alu_ctrl = 4'b0011;                        // ORI
                    3'b111: alu_ctrl = 4'b0010;                        // ANDI
                endcase
            end

            7'b0000011: begin                                   // LOAD
                reg_write  = 1'b1;
                alu_src_b  = 1'b1;
                result_src = 2'b01;
            end

            7'b0100011: begin                                   // STORE
                imm_src   = 3'b001;
                alu_src_b = 1'b1;
                mem_write = 1'b1;
            end

            7'b1100011: begin                                   // BRANCH
                imm_src = 3'b010;
                branch  = 1'b1;
                case (funct3)
                    3'b000, 3'b001: alu_ctrl = 4'b0001;                // BEQ, BNE   -> SUB
                    3'b100, 3'b101: alu_ctrl = 4'b1000;                // BLT, BGE   -> SLT
                    3'b110, 3'b111: alu_ctrl = 4'b1001;                // BLTU, BGEU -> SLTU
                    default:        alu_ctrl = 4'b0001;
                endcase
            end

            7'b1101111: begin                                   // JAL
                reg_write  = 1'b1;
                imm_src    = 3'b100;
                result_src = 2'b10;
                jump       = 1'b1;
            end

            7'b1100111: begin                                   // JALR
                reg_write  = 1'b1;
                alu_src_b  = 1'b1;
                result_src = 2'b10;
                jalr       = 1'b1;
            end

            7'b0110111: begin                                   // LUI
                reg_write = 1'b1;
                imm_src   = 3'b011;
                alu_src_a = 2'b10;
                alu_src_b = 1'b1;
            end

            7'b0010111: begin                                   // AUIPC
                reg_write = 1'b1;
                imm_src   = 3'b011;
                alu_src_a = 2'b01;
                alu_src_b = 1'b1;
            end

            default: ;                                          // unknown opcode: stay at defaults
        endcase
    end

endmodule