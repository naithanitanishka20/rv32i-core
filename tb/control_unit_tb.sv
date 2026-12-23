module control_unit_tb;
    logic [6:0] opcode;
    logic [2:0] funct3;
    logic       funct7_5;
    logic       reg_write, alu_src_b, mem_write, branch, jump, jalr;
    logic [2:0] imm_src;
    logic [1:0] alu_src_a, result_src;
    logic [3:0] alu_ctrl;
    int errors = 0;
    int tests  = 0;

    control_unit dut (.opcode(opcode), .funct3(funct3), .funct7_5(funct7_5),
        .reg_write(reg_write), .imm_src(imm_src), .alu_src_a(alu_src_a), .alu_src_b(alu_src_b),
        .alu_ctrl(alu_ctrl), .mem_write(mem_write), .result_src(result_src),
        .branch(branch), .jump(jump), .jalr(jalr));

    task check(input string name, input [6:0] op, input [2:0] f3, input f7,
               input e_rw, input [2:0] e_imm, input [1:0] e_a, input e_b, input [3:0] e_alu,
               input e_mw, input [1:0] e_res, input e_br, input e_ju, input e_ja);
        begin
            opcode = op; funct3 = f3; funct7_5 = f7;
            #1;
            tests++;
            if (reg_write !== e_rw || imm_src !== e_imm || alu_src_a !== e_a || alu_src_b !== e_b ||
                alu_ctrl !== e_alu || mem_write !== e_mw || result_src !== e_res ||
                branch !== e_br || jump !== e_ju || jalr !== e_ja) begin
                errors++;
                $display("FAIL %s: rw=%b imm=%0d a=%0d b=%b alu=%0d mw=%b res=%0d br=%b ju=%b ja=%b",
                         name, reg_write, imm_src, alu_src_a, alu_src_b, alu_ctrl, mem_write,
                         result_src, branch, jump, jalr);
            end
        end
    endtask

    initial begin
        check("R ADD", 7'b0110011, 3'd0, 1'b0,  1'b1, 3'd0, 2'd0, 1'b0, 4'd0, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("R SUB", 7'b0110011, 3'd0, 1'b1,  1'b1, 3'd0, 2'd0, 1'b0, 4'd1, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("R SLL", 7'b0110011, 3'd1, 1'b0,  1'b1, 3'd0, 2'd0, 1'b0, 4'd5, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("R SLT", 7'b0110011, 3'd2, 1'b0,  1'b1, 3'd0, 2'd0, 1'b0, 4'd8, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("R SLTU", 7'b0110011, 3'd3, 1'b0,  1'b1, 3'd0, 2'd0, 1'b0, 4'd9, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("R XOR", 7'b0110011, 3'd4, 1'b0,  1'b1, 3'd0, 2'd0, 1'b0, 4'd4, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("R SRL", 7'b0110011, 3'd5, 1'b0,  1'b1, 3'd0, 2'd0, 1'b0, 4'd6, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("R SRA", 7'b0110011, 3'd5, 1'b1,  1'b1, 3'd0, 2'd0, 1'b0, 4'd7, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("R OR", 7'b0110011, 3'd6, 1'b0,  1'b1, 3'd0, 2'd0, 1'b0, 4'd3, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("R AND", 7'b0110011, 3'd7, 1'b0,  1'b1, 3'd0, 2'd0, 1'b0, 4'd2, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("I ADDI", 7'b0010011, 3'd0, 1'b0,  1'b1, 3'd0, 2'd0, 1'b1, 4'd0, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("I ADDI bit30=1 still adds", 7'b0010011, 3'd0, 1'b1,  1'b1, 3'd0, 2'd0, 1'b1, 4'd0, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("I SLLI", 7'b0010011, 3'd1, 1'b0,  1'b1, 3'd0, 2'd0, 1'b1, 4'd5, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("I SLTI", 7'b0010011, 3'd2, 1'b0,  1'b1, 3'd0, 2'd0, 1'b1, 4'd8, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("I SLTIU", 7'b0010011, 3'd3, 1'b0,  1'b1, 3'd0, 2'd0, 1'b1, 4'd9, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("I XORI", 7'b0010011, 3'd4, 1'b0,  1'b1, 3'd0, 2'd0, 1'b1, 4'd4, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("I SRLI", 7'b0010011, 3'd5, 1'b0,  1'b1, 3'd0, 2'd0, 1'b1, 4'd6, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("I SRAI", 7'b0010011, 3'd5, 1'b1,  1'b1, 3'd0, 2'd0, 1'b1, 4'd7, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("I ORI", 7'b0010011, 3'd6, 1'b0,  1'b1, 3'd0, 2'd0, 1'b1, 4'd3, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("I ANDI", 7'b0010011, 3'd7, 1'b0,  1'b1, 3'd0, 2'd0, 1'b1, 4'd2, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("LOAD lw", 7'b0000011, 3'd2, 1'b0,  1'b1, 3'd0, 2'd0, 1'b1, 4'd0, 1'b0, 2'd1, 1'b0, 1'b0, 1'b0);
        check("STORE sw", 7'b0100011, 3'd2, 1'b0,  1'b0, 3'd1, 2'd0, 1'b1, 4'd0, 1'b1, 2'd0, 1'b0, 1'b0, 1'b0);
        check("BRANCH BEQ", 7'b1100011, 3'd0, 1'b0,  1'b0, 3'd2, 2'd0, 1'b0, 4'd1, 1'b0, 2'd0, 1'b1, 1'b0, 1'b0);
        check("BRANCH BNE", 7'b1100011, 3'd1, 1'b0,  1'b0, 3'd2, 2'd0, 1'b0, 4'd1, 1'b0, 2'd0, 1'b1, 1'b0, 1'b0);
        check("BRANCH BLT", 7'b1100011, 3'd4, 1'b0,  1'b0, 3'd2, 2'd0, 1'b0, 4'd8, 1'b0, 2'd0, 1'b1, 1'b0, 1'b0);
        check("BRANCH BGE", 7'b1100011, 3'd5, 1'b0,  1'b0, 3'd2, 2'd0, 1'b0, 4'd8, 1'b0, 2'd0, 1'b1, 1'b0, 1'b0);
        check("BRANCH BLTU", 7'b1100011, 3'd6, 1'b0,  1'b0, 3'd2, 2'd0, 1'b0, 4'd9, 1'b0, 2'd0, 1'b1, 1'b0, 1'b0);
        check("BRANCH BGEU", 7'b1100011, 3'd7, 1'b0,  1'b0, 3'd2, 2'd0, 1'b0, 4'd9, 1'b0, 2'd0, 1'b1, 1'b0, 1'b0);
        check("JAL", 7'b1101111, 3'd0, 1'b0,  1'b1, 3'd4, 2'd0, 1'b0, 4'd0, 1'b0, 2'd2, 1'b0, 1'b1, 1'b0);
        check("JALR", 7'b1100111, 3'd0, 1'b0,  1'b1, 3'd0, 2'd0, 1'b1, 4'd0, 1'b0, 2'd2, 1'b0, 1'b0, 1'b1);
        check("LUI", 7'b0110111, 3'd0, 1'b0,  1'b1, 3'd3, 2'd2, 1'b1, 4'd0, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("AUIPC", 7'b0010111, 3'd0, 1'b0,  1'b1, 3'd3, 2'd1, 1'b1, 4'd0, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("unknown opcode", 7'b1111111, 3'd7, 1'b1,  1'b0, 3'd0, 2'd0, 1'b0, 4'd0, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);
        check("all-zero opcode", 7'b0000000, 3'd0, 1'b0,  1'b0, 3'd0, 2'd0, 1'b0, 4'd0, 1'b0, 2'd0, 1'b0, 1'b0, 1'b0);

        $display("%0d tests, %0d errors", tests, errors);
        if (errors == 0) $display("ALL TESTS PASSED");
        $finish;
    end
endmodule