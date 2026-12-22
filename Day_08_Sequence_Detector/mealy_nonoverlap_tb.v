
`timescale 1ns/1ps

module mealy_nonoverlap_tb;

    reg clk;
    reg rst;
    reg din;

    wire dout;

    integer pass_count;
    integer fail_count;

    // Connect the sequence detector
    mealy_nonoverlap uut (
        .clk(clk),
        .rst(rst),
        .din(din),
        .dout(dout)
    );

    // Generate clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Apply input and check the output
    task check_bit;
        input data;
        input expected;
        begin
            @(negedge clk);
            din = data;

            #1;

            if (dout === expected) begin
                pass_count = pass_count + 1;
                $display("PASS | Input = %b | Output = %b",
                         din, dout);
            end
            else begin
                fail_count = fail_count + 1;
                $display("FAIL | Input = %b | Output = %b | Expected = %b",
                         din, dout, expected);
            end

            @(posedge clk);
            #1;
        end
    endtask

    initial begin

        $dumpfile("mealy_nonoverlap.vcd");
        $dumpvars(0, mealy_nonoverlap_tb);

        pass_count = 0;
        fail_count = 0;

        rst = 1;
        din = 0;

        repeat (2) @(negedge clk);
        rst = 0;

        $display("\nStarting Mealy Non-Overlapping Testbench");
        $display("----------------------------------------");

        // Test 1: Detect 1011
        check_bit(1, 0);
        check_bit(0, 0);
        check_bit(1, 0);
        check_bit(1, 1);

        // Test 2: No valid sequence
        check_bit(0, 0);
        check_bit(0, 0);
        check_bit(0, 0);
        check_bit(0, 0);

        // Test 3: Repeated ones
        check_bit(1, 0);
        check_bit(1, 0);
        check_bit(1, 0);
        check_bit(1, 0);

        // Test 4: Detect another 1011
        check_bit(1, 0);
        check_bit(0, 0);
        check_bit(1, 0);
        check_bit(1, 1);

        // Test 5: Non-overlapping check
        // Input sequence: 1011011
        check_bit(1, 0);
        check_bit(0, 0);
        check_bit(1, 0);
        check_bit(1, 1);
        check_bit(0, 0);
        check_bit(1, 0);
        check_bit(1, 1);

        // Display final result
        $display("\n----------------------------------------");
        $display("Simulation Summary");
        $display("Total Passed : %0d", pass_count);
        $display("Total Failed : %0d", fail_count);
        $display("----------------------------------------");

        if (fail_count == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: TEST FAILED");

        $finish;
    end

endmodule
