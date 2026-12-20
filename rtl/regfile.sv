module regfile (
    input  logic        clk,
    input  logic        we,
    input  logic [4:0]  rs1, rs2, rd,
    input  logic [31:0] wd,
    output logic [31:0] rd1, rd2
);

    logic [31:0] regs [31:0];    // 32 registers, 32 bits each

    // WRITE: clocked. Ignore writes to x0.
    always_ff @(posedge clk) begin
        if (we && rd != 5'd0)
            regs[rd] <= wd;
    end

    // READ: combinational. x0 always reads as zero.
    assign rd1 = (rs1 == 5'd0) ? 32'b0 : regs[rs1];
    assign rd2 = (rs2 == 5'd0) ? 32'b0 : regs[rs2];

endmodule