module imem (
    input  logic [31:0] pc,
    output logic [31:0] instr
);

    logic [31:0] mem [0:255];            // 256 words = 1 KB of instructions

    initial begin
        for (int i = 0; i < 256; i++)
            mem[i] = 32'h00000013;       // fill with NOP (addi x0, x0, 0)
    end

    assign instr = mem[pc[9:2]];         // word-aligned: ignore the two low bits

endmodule
