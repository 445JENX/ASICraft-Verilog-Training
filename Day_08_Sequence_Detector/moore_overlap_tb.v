
`timescale 1ns/1ps

module moore_overlap_tb;

    reg clk;
    reg rst;
    reg din;

    wire dout;

    integer pass_count;
    integer fail_count;

    // DUT instantiation
    moore_overlap uut (
        .clk(clk),
        .rst(rst),
        .din(din),
        .dout(dout)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Apply input and check output
    task check_bit;
        input data;
        input expected;

        begin
            @(negedge clk);
            din = data;

            @(posedge clk);
            #1;

            if (dout === expected) begin
                pass_count = pass_count + 1;

                $display("PASS | din=%b | dout=%b",
                         din, dout);
            end
            else begin
                fail_count = fail_count + 1;

                $display("FAIL | din=%b | dout=%b | expected=%b",
                         din, dout, expected);
            end
        end
    endtask

    // Reset task
    task apply_reset;
        begin
            @(negedge clk);
            rst = 1;
            din = 0;

            repeat (2) @(posedge clk);

            @(negedge clk);
            rst = 0;
        end
    endtask

    // Main test sequence
    initial begin

        $dumpfile("moore_overlap.vcd");
        $dumpvars(0, moore_overlap_tb);

        pass_count = 0;
        fail_count = 0;

        rst = 1;
        din = 0;

        repeat (2) @(posedge clk);

        @(negedge clk);
        rst = 0;

        $display("\nMoore Overlapping Sequence Detector");
        $display("-----------------------------------");

        // Test 1: Detect 1011
        check_bit(1, 0);
        check_bit(0, 0);
        check_bit(1, 0);
        check_bit(1, 1);

        // Test 2: No valid sequence
        apply_reset;

        check_bit(0, 0);
        check_bit(0, 0);
        check_bit(0, 0);
        check_bit(0, 0);

        // Test 3: Repeated ones
        apply_reset;

        check_bit(1, 0);
        check_bit(1, 0);
        check_bit(1, 0);
        check_bit(1, 0);
        check_bit(1, 0);

        // Test 4: Overlapping sequence
        // Input: 1011011
        // Expected detections: Two

        apply_reset;

        check_bit(1, 0);
        check_bit(0, 0);
        check_bit(1, 0);
        check_bit(1, 1);
        check_bit(0, 0);
        check_bit(1, 0);
        check_bit(1, 1);

        // Test 5: Another detection
        apply_reset;

        check_bit(1, 0);
        check_bit(0, 0);
        check_bit(1, 0);
        check_bit(1, 1);
        check_bit(1, 0);
        check_bit(0, 0);
        check_bit(1, 0);
        check_bit(1, 1);

        // Simulation summary
        $display("\n-----------------------------------");
        $display("Simulation Summary");
        $display("Total Passed : %0d", pass_count);
        $display("Total Failed : %0d", fail_count);
        $display("-----------------------------------");

        if (fail_count == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: TEST FAILED");

        $finish;
    end

endmodule
