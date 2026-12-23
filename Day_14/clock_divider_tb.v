
`timescale 1ns/1ps

module clock_divider_tb;

    reg clk;
    reg rst;

    wire clk_div2;
    wire clk_div3;
    wire clk_div4;

    integer cycle;
    integer errors;

    reg expected_div2;
    reg expected_div3;
    reg expected_div4;

    clock_divider uut (
        .clk(clk),
        .rst(rst),
        .clk_div2(clk_div2),
        .clk_div3(clk_div3),
        .clk_div4(clk_div4)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        cycle = 0;
        errors = 0;

        $dumpfile("clock_divider.vcd");
        $dumpvars(0, clock_divider_tb);

        repeat (2) @(posedge clk);

        @(negedge clk);
        rst = 0;

        // Check 40 clock cycles
        repeat (40) begin
            @(posedge clk);
            #1;

            cycle = cycle + 1;

            expected_div2 = (cycle % 2);
            expected_div3 = (cycle % 3 == 1);
            expected_div4 = (cycle % 4 >= 2);

            if (clk_div2 !== expected_div2) begin
                $display("FAIL: Divide-by-2 at cycle %0d", cycle);
                errors = errors + 1;
            end

            if (clk_div3 !== expected_div3) begin
                $display("FAIL: Divide-by-3 at cycle %0d", cycle);
                errors = errors + 1;
            end

            if (clk_div4 !== expected_div4) begin
                $display("FAIL: Divide-by-4 at cycle %0d", cycle);
                errors = errors + 1;
            end
        end

        if (errors == 0)
            $display("ALL CLOCK DIVIDER TESTS PASSED");
        else
            $display("CLOCK DIVIDER TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
