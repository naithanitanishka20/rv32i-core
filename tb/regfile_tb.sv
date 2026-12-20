module regfile_tb;
    logic        clk = 0;
    logic        we;
    logic [4:0]  rs1, rs2, rd;
    logic [31:0] wd, rd1, rd2;
    int errors = 0;
    int tests  = 0;

    regfile dut (.clk(clk), .we(we), .rs1(rs1), .rs2(rs2), .rd(rd),
                 .wd(wd), .rd1(rd1), .rd2(rd2));

    always #5 clk = ~clk;

    // Write one register: set inputs at a falling edge, the write lands on the next rising edge
    task write_reg(input [4:0] r, input [31:0] v);
        begin
            @(negedge clk);
            we = 1; rd = r; wd = v;
            @(negedge clk);
            we = 0;
        end
    endtask

    // Read both ports and compare with expected values
    task check(input [4:0] a1, input [4:0] a2,
               input [31:0] exp1, input [31:0] exp2, input string name);
        begin
            rs1 = a1; rs2 = a2;
            #1;
            tests++;
            if (rd1 !== exp1 || rd2 !== exp2) begin
                errors++;
                $display("FAIL %s: rd1=%h (exp %h) rd2=%h (exp %h)", name, rd1, exp1, rd2, exp2);
            end
        end
    endtask

    initial begin
        we = 0; rs1 = 0; rs2 = 0; rd = 0; wd = 0;

        // x0 reads zero even before anything is written
        check(5'd0, 5'd0, 32'h0, 32'h0, "x0 reads 0 at start");

        // write then read back
        write_reg(5'd5, 32'hDEADBEEF);
        check(5'd5, 5'd0, 32'hDEADBEEF, 32'h0, "read x5 on port 1");
        check(5'd0, 5'd5, 32'h0, 32'hDEADBEEF, "read x5 on port 2");

        // writes to x0 are ignored
        write_reg(5'd0, 32'hFFFFFFFF);
        check(5'd0, 5'd0, 32'h0, 32'h0, "write to x0 ignored");

        // two different registers read at once
        write_reg(5'd10, 32'h12345678);
        check(5'd5, 5'd10, 32'hDEADBEEF, 32'h12345678, "two reads at once");

        // same register on both ports
        check(5'd10, 5'd10, 32'h12345678, 32'h12345678, "same reg on both ports");

        // we = 0 means no write
        @(negedge clk);
        we = 0; rd = 5'd5; wd = 32'h0BADF00D;
        @(negedge clk);
        check(5'd5, 5'd0, 32'hDEADBEEF, 32'h0, "no write when we=0");

        // overwrite
        write_reg(5'd5, 32'd1);
        check(5'd5, 5'd10, 32'd1, 32'h12345678, "overwrite x5");

        // all registers x1..x31 hold distinct values
        for (int i = 1; i < 32; i++)
            write_reg(i[4:0], i * 32'h01010101);
        for (int i = 1; i < 32; i++)
            check(i[4:0], 5'd0, i * 32'h01010101, 32'h0, "sweep x1..x31");
        check(5'd0, 5'd31, 32'h0, 31 * 32'h01010101, "x0 still zero after sweep");

        $display("%0d tests, %0d errors", tests, errors);
        if (errors == 0) $display("ALL TESTS PASSED");
        $finish;
    end
endmodule