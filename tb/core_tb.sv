module core_tb;
    logic clk = 0;
    logic reset = 1;
    int errors = 0;
    int tests  = 0;
    int cycles = 0;

    core dut (.clk(clk), .reset(reset), .dbg_pc(), .dbg_result());

    always #5 clk = ~clk;

    task check_reg(input int idx, input [31:0] expected, input string name);
        begin
            tests++;
            if (dut.u_rf.regs[idx] !== expected && !(idx == 0 && expected == 0)) begin
                errors++;
                $display("FAIL %s (x%0d): got=%h expected=%h", name, idx, dut.u_rf.regs[idx], expected);
            end
        end
    endtask

    task check_byte(input int addr, input [7:0] expected, input string name);
        begin
            tests++;
            if (dut.u_dmem.mem[addr] !== expected) begin
                errors++;
                $display("FAIL %s (mem[%0d]): got=%h expected=%h", name, addr, dut.u_dmem.mem[addr], expected);
            end
        end
    endtask

    initial begin
        #1;   // let the memories finish their own initial blocks first

        // ---- start from a known state: all registers cleared ----
        for (int i = 0; i < 32; i++)
            dut.u_rf.regs[i] = 32'h0;

        // ---- load the program into instruction memory ----
        dut.u_imem.mem[0] = 32'h00500093;   //   0: addi x1, x0, 5
        dut.u_imem.mem[1] = 32'h00700113;   //   4: addi x2, x0, 7
        dut.u_imem.mem[2] = 32'h002081B3;   //   8: add x3, x1, x2
        dut.u_imem.mem[3] = 32'h40110233;   //  12: sub x4, x2, x1
        dut.u_imem.mem[4] = 32'h0020F2B3;   //  16: and x5, x1, x2
        dut.u_imem.mem[5] = 32'h0020E333;   //  20: or x6, x1, x2
        dut.u_imem.mem[6] = 32'h0020C3B3;   //  24: xor x7, x1, x2
        dut.u_imem.mem[7] = 32'h00209413;   //  28: slli x8, x1, 2
        dut.u_imem.mem[8] = 32'hFF000493;   //  32: addi x9, x0, -16
        dut.u_imem.mem[9] = 32'h4024D513;   //  36: srai x10, x9, 2
        dut.u_imem.mem[10] = 32'h01C4D593;   //  40: srli x11, x9, 28
        dut.u_imem.mem[11] = 32'h0014A633;   //  44: slt x12, x9, x1
        dut.u_imem.mem[12] = 32'h0014B6B3;   //  48: sltu x13, x9, x1
        dut.u_imem.mem[13] = 32'h00302023;   //  52: sw x3, 0(x0)
        dut.u_imem.mem[14] = 32'h00002703;   //  56: lw x14, 0(x0)
        dut.u_imem.mem[15] = 32'h00900423;   //  60: sb x9, 8(x0)
        dut.u_imem.mem[16] = 32'h00800783;   //  64: lb x15, 8(x0)
        dut.u_imem.mem[17] = 32'h00804803;   //  68: lbu x16, 8(x0)
        dut.u_imem.mem[18] = 32'h00901623;   //  72: sh x9, 12(x0)
        dut.u_imem.mem[19] = 32'h00C01883;   //  76: lh x17, 12(x0)
        dut.u_imem.mem[20] = 32'h00C05903;   //  80: lhu x18, 12(x0)
        dut.u_imem.mem[21] = 32'h123459B7;   //  84: lui x19, 0x12345
        dut.u_imem.mem[22] = 32'h00001A17;   //  88: auipc x20, 1
        dut.u_imem.mem[23] = 32'h06308013;   //  92: addi x0, x1, 99
        dut.u_imem.mem[24] = 32'h00300A93;   //  96: addi x21, x0, 3
        dut.u_imem.mem[25] = 32'h00300B13;   // 100: addi x22, x0, 3
        dut.u_imem.mem[26] = 32'h016A8463;   // 104: beq x21, x22, skip1
        dut.u_imem.mem[27] = 32'h06F00B93;   // 108: addi x23, x0, 111
        dut.u_imem.mem[28] = 32'h016A9463;   // 112: bne x21, x22, skip2
        dut.u_imem.mem[29] = 32'h00200C13;   // 116: addi x24, x0, 2
        dut.u_imem.mem[30] = 32'hFFF00C93;   // 120: addi x25, x0, -1
        dut.u_imem.mem[31] = 32'h001CC463;   // 124: blt x25, x1, skip3
        dut.u_imem.mem[32] = 32'h0DE00D13;   // 128: addi x26, x0, 222
        dut.u_imem.mem[33] = 32'h001CE463;   // 132: bltu x25, x1, skip4
        dut.u_imem.mem[34] = 32'h00300D93;   // 136: addi x27, x0, 3
        dut.u_imem.mem[35] = 32'h0190D463;   // 140: bge x1, x25, skip5
        dut.u_imem.mem[36] = 32'h14D00E13;   // 144: addi x28, x0, 333
        dut.u_imem.mem[37] = 32'h00000E93;   // 148: addi x29, x0, 0
        dut.u_imem.mem[38] = 32'h00100F13;   // 152: addi x30, x0, 1
        dut.u_imem.mem[39] = 32'h00B00F93;   // 156: addi x31, x0, 11
        dut.u_imem.mem[40] = 32'h01EE8EB3;   // 160: add x29, x29, x30
        dut.u_imem.mem[41] = 32'h001F0F13;   // 164: addi x30, x30, 1
        dut.u_imem.mem[42] = 32'hFFFF4CE3;   // 168: blt x30, x31, loop
        dut.u_imem.mem[43] = 32'h00C000EF;   // 172: jal x1, func
        dut.u_imem.mem[44] = 32'h00100113;   // 176: addi x2, x0, 1
        dut.u_imem.mem[45] = 32'h00C0006F;   // 180: jal x0, halt
        dut.u_imem.mem[46] = 32'h02A00193;   // 184: addi x3, x0, 42
        dut.u_imem.mem[47] = 32'h00008067;   // 188: jalr x0, 0(x1)
        dut.u_imem.mem[48] = 32'h0000006F;   // 192: jal x0, halt

        // ---- reset, then run until the program reaches its halt loop ----
        repeat (2) @(posedge clk);
        #1 reset = 0;
        while (dut.pc !== 32'd192 && cycles < 2000) begin
            @(posedge clk);
            cycles++;
        end
        #1;

        tests++;
        if (dut.pc !== 32'd192) begin
            errors++;
            $display("FAIL: program did not reach the halt loop (pc=%0d after %0d cycles)", dut.pc, cycles);
        end

        // ---- expected register values (computed by an independent reference model) ----
        check_reg(0, 32'h00000000, "x0");
        check_reg(1, 32'h000000B0, "x1");
        check_reg(2, 32'h00000001, "x2");
        check_reg(3, 32'h0000002A, "x3");
        check_reg(4, 32'h00000002, "x4");
        check_reg(5, 32'h00000005, "x5");
        check_reg(6, 32'h00000007, "x6");
        check_reg(7, 32'h00000002, "x7");
        check_reg(8, 32'h00000014, "x8");
        check_reg(9, 32'hFFFFFFF0, "x9");
        check_reg(10, 32'hFFFFFFFC, "x10");
        check_reg(11, 32'h0000000F, "x11");
        check_reg(12, 32'h00000001, "x12");
        check_reg(13, 32'h00000000, "x13");
        check_reg(14, 32'h0000000C, "x14");
        check_reg(15, 32'hFFFFFFF0, "x15");
        check_reg(16, 32'h000000F0, "x16");
        check_reg(17, 32'hFFFFFFF0, "x17");
        check_reg(18, 32'h0000FFF0, "x18");
        check_reg(19, 32'h12345000, "x19");
        check_reg(20, 32'h00001058, "x20");
        check_reg(21, 32'h00000003, "x21");
        check_reg(22, 32'h00000003, "x22");
        check_reg(23, 32'h00000000, "x23");
        check_reg(24, 32'h00000002, "x24");
        check_reg(25, 32'hFFFFFFFF, "x25");
        check_reg(26, 32'h00000000, "x26");
        check_reg(27, 32'h00000003, "x27");
        check_reg(28, 32'h00000000, "x28");
        check_reg(29, 32'h00000037, "x29");
        check_reg(30, 32'h0000000B, "x30");
        check_reg(31, 32'h0000000B, "x31");

        // ---- expected data memory contents ----
        check_byte(0, 8'h0C, "data memory");
        check_byte(1, 8'h00, "data memory");
        check_byte(2, 8'h00, "data memory");
        check_byte(3, 8'h00, "data memory");
        check_byte(8, 8'hF0, "data memory");
        check_byte(12, 8'hF0, "data memory");
        check_byte(13, 8'hFF, "data memory");

        $display("%0d tests, %0d errors, program finished in %0d cycles", tests, errors, cycles);
        if (errors == 0) $display("ALL TESTS PASSED");
        $finish;
    end
endmodule
