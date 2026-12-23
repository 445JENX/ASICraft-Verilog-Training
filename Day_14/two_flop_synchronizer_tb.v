
`timescale 1ns/1ps

module two_flop_synchronizer_tb;

    reg clk;
    reg src_clk;
    reg rst;
    reg async_in;

    wire sync_out;

    integer errors;
    integer cycle_count;

    reg model_stage1;
    reg model_stage2;

    two_flop_synchronizer uut (
        .clk(clk),
        .rst(rst),
        .async_in(async_in),
        .sync_out(sync_out)
    );

    // Destination clock: 10 ns period
    always #5 clk = ~clk;

    // Source clock: 14 ns period
    always #7 src_clk = ~src_clk;

    // Generate input changes in the source clock domain
    always @(posedge src_clk) begin
        if (!rst)
            async_in <= ~async_in;
    end

    // Reference model for the two-stage synchronizer
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            model_stage1 <= 0;
            model_stage2 <= 0;
        end
        else begin
            model_stage1 <= async_in;
            model_stage2 <= model_stage1;
        end
    end

    // Check the synchronized output
    always @(posedge clk) begin
        if (!rst) begin
            #1;
            cycle_count = cycle_count + 1;

            if (sync_out !== model_stage2) begin
                $display("FAIL: Cycle=%0d Expected=%b Got=%b",
                         cycle_count, model_stage2, sync_out);
                errors = errors + 1;
            end
        end
    end

    initial begin
        clk = 0;
        src_clk = 0;
        rst = 1;
        async_in = 0;

        errors = 0;
        cycle_count = 0;

        $dumpfile("two_flop_synchronizer.vcd");
        $dumpvars(0, two_flop_synchronizer_tb);

        // Apply reset
        #20;
        rst = 0;

        // Allow both clocks to run
        repeat (40) @(posedge clk);

        #2;

        if (errors == 0)
            $display("ALL TWO-FLOP SYNCHRONIZER TESTS PASSED");
        else
            $display("SYNCHRONIZER TESTS FAILED: %0d errors",
                     errors);

        $finish;
    end

endmodule
