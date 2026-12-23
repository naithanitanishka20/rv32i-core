module immgen_tb;
    logic [31:0] instr, imm;
    logic [2:0]  imm_src;
    int errors = 0;
    int tests  = 0;

    immgen dut (.instr(instr), .imm_src(imm_src), .imm(imm));

    task check(input [31:0] i, input [2:0] src, input [31:0] expected, input string name);
        begin
            instr = i; imm_src = src;
            #1;
            tests++;
            if (imm !== expected) begin
                errors++;
                $display("FAIL %s: instr=%h got=%h expected=%h", name, i, imm, expected);
            end
        end
    endtask

    initial begin
        check(32'h00500093, 3'd0, 32'h00000005, "I addi x1,x0,5");
        check(32'hFFF00113, 3'd0, 32'hFFFFFFFF, "I addi x2,x0,-1");
        check(32'h00812183, 3'd0, 32'h00000008, "I lw x3,8(x2)");
        check(32'h80000093, 3'd0, 32'hFFFFF800, "I most negative");
        check(32'h7FF00093, 3'd0, 32'h000007FF, "I most positive");
        check(32'h00312623, 3'd1, 32'h0000000C, "S sw x3,12(x2)");
        check(32'hFE312E23, 3'd1, 32'hFFFFFFFC, "S sw x3,-4(x2)");
        check(32'h7E312FA3, 3'd1, 32'h000007FF, "S low bits 0x7FF");
        check(32'h00208463, 3'd2, 32'h00000008, "B beq +8");
        check(32'hFE208CE3, 3'd2, 32'hFFFFFFF8, "B beq -8");
        check(32'h000000E3, 3'd2, 32'h00000800, "B bit 11 (+2048)");
        check(32'h7E000FE3, 3'd2, 32'h00000FFE, "B max +4094");
        check(32'h80000063, 3'd2, 32'hFFFFF000, "B min -4096");
        check(32'h123452B7, 3'd3, 32'h12345000, "U lui 0x12345");
        check(32'hFFFFF097, 3'd3, 32'hFFFFF000, "U auipc 0xFFFFF");
        check(32'h010000EF, 3'd4, 32'h00000010, "J jal +16");
        check(32'hFFDFF06F, 3'd4, 32'hFFFFFFFC, "J jal -4");
        check(32'h0000106F, 3'd4, 32'h00001000, "J jal +4096");
        check(32'h0010006F, 3'd4, 32'h00000800, "J jal +2048");
        check(32'h8000006F, 3'd4, 32'hFFF00000, "J jal -1048576");

        $display("%0d tests, %0d errors", tests, errors);
        if (errors == 0) $display("ALL TESTS PASSED");
        $finish;
    end
endmodule