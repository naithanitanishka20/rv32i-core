module alu_tb;
    logic [31:0] a, b, result;
    logic [3:0]  alu_ctrl;
    logic        zero;
    int errors = 0;
    int tests  = 0;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    task check(input [3:0] op, input [31:0] x, input [31:0] y,
               input [31:0] expected, input string name);
        begin
            alu_ctrl = op; a = x; b = y;
            #1;
            tests++;
            if (result !== expected || zero !== (expected == 32'b0)) begin
                errors++;
                $display("FAIL %s: a=%h b=%h got=%h expected=%h zero=%b",
                         name, x, y, result, expected, zero);
            end
        end
    endtask

    initial begin
        check(4'b0000, 32'd5,         32'd7,         32'd12,       "ADD");
        check(4'b0000, 32'hFFFFFFFF,  32'd1,         32'd0,        "ADD wraps to zero");
        check(4'b0001, 32'd5,         32'd7,         32'hFFFFFFFE, "SUB negative");
        check(4'b0001, 32'd9,         32'd9,         32'd0,        "SUB equal");
        check(4'b0010, 32'hF0F0F0F0,  32'hFF00FF00,  32'hF000F000, "AND");
        check(4'b0011, 32'hF0F0F0F0,  32'h0F0F0F0F,  32'hFFFFFFFF, "OR");
        check(4'b0100, 32'hFFFF0000,  32'hFF00FF00,  32'h00FFFF00, "XOR");
        check(4'b0101, 32'd1,         32'd31,        32'h80000000, "SLL by 31");
        check(4'b0101, 32'd1,         32'd32,        32'd1,        "SLL uses b[4:0] only");
        check(4'b0110, 32'h80000000,  32'd1,         32'h40000000, "SRL");
        check(4'b0111, 32'h80000000,  32'd1,         32'hC0000000, "SRA negative");
        check(4'b0111, 32'h40000000,  32'd1,         32'h20000000, "SRA positive");
        check(4'b0111, 32'h80000000,  32'd31,        32'hFFFFFFFF, "SRA by 31");
        check(4'b1000, 32'hFFFFFFFF,  32'd1,         32'd1,        "SLT -1 < 1");
        check(4'b1001, 32'hFFFFFFFF,  32'd1,         32'd0,        "SLTU big < 1");
        check(4'b1000, 32'd1,         32'hFFFFFFFF,  32'd0,        "SLT 1 < -1");
        check(4'b1001, 32'd1,         32'hFFFFFFFF,  32'd1,        "SLTU 1 < big");
        check(4'b1000, 32'd3,         32'd3,         32'd0,        "SLT equal");
        check(4'b1111, 32'd5,         32'd5,         32'd0,        "unused code gives 0");

        $display("%0d tests, %0d errors", tests, errors);
        if (errors == 0) $display("ALL TESTS PASSED");
        $finish;
    end
endmodule