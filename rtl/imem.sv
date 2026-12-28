module imem (
    input  logic [31:0] pc,
    output logic [31:0] instr
);

    logic [31:0] mem [0:255];            // 256 words = 1 KB of instructions

    initial begin
        for (int i = 0; i < 256; i++)
            mem[i] = 32'h00000013;       // fill with NOP (addi x0, x0, 0)

        // Test program built in so synthesis keeps real logic
        mem[0] = 32'h00500093;   //   0: addi x1, x0, 5
        mem[1] = 32'h00700113;   //   4: addi x2, x0, 7
        mem[2] = 32'h002081B3;   //   8: add x3, x1, x2
        mem[3] = 32'h40110233;   //  12: sub x4, x2, x1
        mem[4] = 32'h0020F2B3;   //  16: and x5, x1, x2
        mem[5] = 32'h0020E333;   //  20: or x6, x1, x2
        mem[6] = 32'h0020C3B3;   //  24: xor x7, x1, x2
        mem[7] = 32'h00209413;   //  28: slli x8, x1, 2
        mem[8] = 32'hFF000493;   //  32: addi x9, x0, -16
        mem[9] = 32'h4024D513;   //  36: srai x10, x9, 2
        mem[10] = 32'h01C4D593;   //  40: srli x11, x9, 28
        mem[11] = 32'h0014A633;   //  44: slt x12, x9, x1
        mem[12] = 32'h0014B6B3;   //  48: sltu x13, x9, x1
        mem[13] = 32'h00302023;   //  52: sw x3, 0(x0)
        mem[14] = 32'h00002703;   //  56: lw x14, 0(x0)
        mem[15] = 32'h00900423;   //  60: sb x9, 8(x0)
        mem[16] = 32'h00800783;   //  64: lb x15, 8(x0)
        mem[17] = 32'h00804803;   //  68: lbu x16, 8(x0)
        mem[18] = 32'h00901623;   //  72: sh x9, 12(x0)
        mem[19] = 32'h00C01883;   //  76: lh x17, 12(x0)
        mem[20] = 32'h00C05903;   //  80: lhu x18, 12(x0)
        mem[21] = 32'h123459B7;   //  84: lui x19, 0x12345
        mem[22] = 32'h00001A17;   //  88: auipc x20, 1
        mem[23] = 32'h06308013;   //  92: addi x0, x1, 99
        mem[24] = 32'h00300A93;   //  96: addi x21, x0, 3
        mem[25] = 32'h00300B13;   // 100: addi x22, x0, 3
        mem[26] = 32'h016A8463;   // 104: beq x21, x22, skip1
        mem[27] = 32'h06F00B93;   // 108: addi x23, x0, 111
        mem[28] = 32'h016A9463;   // 112: bne x21, x22, skip2
        mem[29] = 32'h00200C13;   // 116: addi x24, x0, 2
        mem[30] = 32'hFFF00C93;   // 120: addi x25, x0, -1
        mem[31] = 32'h001CC463;   // 124: blt x25, x1, skip3
        mem[32] = 32'h0DE00D13;   // 128: addi x26, x0, 222
        mem[33] = 32'h001CE463;   // 132: bltu x25, x1, skip4
        mem[34] = 32'h00300D93;   // 136: addi x27, x0, 3
        mem[35] = 32'h0190D463;   // 140: bge x1, x25, skip5
        mem[36] = 32'h14D00E13;   // 144: addi x28, x0, 333
        mem[37] = 32'h00000E93;   // 148: addi x29, x0, 0
        mem[38] = 32'h00100F13;   // 152: addi x30, x0, 1
        mem[39] = 32'h00B00F93;   // 156: addi x31, x0, 11
        mem[40] = 32'h01EE8EB3;   // 160: add x29, x29, x30
        mem[41] = 32'h001F0F13;   // 164: addi x30, x30, 1
        mem[42] = 32'hFFFF4CE3;   // 168: blt x30, x31, loop
        mem[43] = 32'h00C000EF;   // 172: jal x1, func
        mem[44] = 32'h00100113;   // 176: addi x2, x0, 1
        mem[45] = 32'h00C0006F;   // 180: jal x0, halt
        mem[46] = 32'h02A00193;   // 184: addi x3, x0, 42
        mem[47] = 32'h00008067;   // 188: jalr x0, 0(x1)
        mem[48] = 32'h0000006F;   // 192: jal x0, halt
    end

    assign instr = mem[pc[9:2]];         // word-aligned: ignore the two low bits

endmodule
