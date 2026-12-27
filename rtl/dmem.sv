module dmem (
    input  logic        clk,
    input  logic        we,
    input  logic [2:0]  funct3,          // selects byte / half-word / word
    input  logic [31:0] addr,
    input  logic [31:0] wdata,
    output logic [31:0] rdata
);

    logic [7:0] mem [0:1023];            // 1 KB, byte addressable, little-endian

    logic [9:0] a0, a1, a2, a3;
    assign a0 = addr[9:0];
    assign a1 = addr[9:0] + 10'd1;
    assign a2 = addr[9:0] + 10'd2;
    assign a3 = addr[9:0] + 10'd3;

    initial begin
        for (int i = 0; i < 1024; i++)
            mem[i] = 8'h00;
    end

    // WRITE: clocked
    always_ff @(posedge clk) begin
        if (we) begin
            case (funct3)
                3'b000: mem[a0] <= wdata[7:0];                                      // SB
                3'b001: begin mem[a0] <= wdata[7:0]; mem[a1] <= wdata[15:8]; end    // SH
                3'b010: begin                                                       // SW
                    mem[a0] <= wdata[7:0];
                    mem[a1] <= wdata[15:8];
                    mem[a2] <= wdata[23:16];
                    mem[a3] <= wdata[31:24];
                end
                default: ;
            endcase
        end
    end

    // READ: combinational, with sign or zero extension for sub-word loads
    always_comb begin
        case (funct3)
            3'b000:  rdata = {{24{mem[a0][7]}}, mem[a0]};                           // LB
            3'b001:  rdata = {{16{mem[a1][7]}}, mem[a1], mem[a0]};                  // LH
            3'b010:  rdata = {mem[a3], mem[a2], mem[a1], mem[a0]};                  // LW
            3'b100:  rdata = {24'b0, mem[a0]};                                      // LBU
            3'b101:  rdata = {16'b0, mem[a1], mem[a0]};                             // LHU
            default: rdata = 32'b0;
        endcase
    end

endmodule
