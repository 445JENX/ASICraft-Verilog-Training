
`timescale 1ns/1ps

module traffic_light_tb;

    reg clk;
    reg reset;

    wire [2:0] a;
    wire [2:0] b;

    integer pass_count;
    integer fail_count;

    // Connect traffic light controller
    traffic_light uut (
        .clk(clk),
        .reset(reset),
        .a(a),
        .b(b)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Check traffic light output for a given number of cycles
    task check_light;
        input [2:0] expected_a;
        input [2:0] expected_b;
        input integer cycles;

        integer i;

        begin
            for (i = 0; i < cycles; i = i + 1) begin

                @(posedge clk);
                #1;

                if ((a === expected_a) && (b === expected_b)) begin
                    pass_count = pass_count + 1;

                    $display("PASS | A=%b | B=%b | Time=%0t",
                             a, b, $time);
                end
                else begin
                    fail_count = fail_count + 1;

                    $display("FAIL | A=%b | B=%b | Expected A=%b B=%b",
                             a, b, expected_a, expected_b);
                end
            end
        end
    endtask

    // Apply reset
    task apply_reset;
        begin
            @(negedge clk);
            reset = 1;

            @(posedge clk);
            #1;

            if ((a === 3'b100) && (b === 3'b100)) begin
                pass_count = pass_count + 1;
                $display("PASS | Reset operation");
            end
            else begin
                fail_count = fail_count + 1;
                $display("FAIL | Reset operation");
            end

            @(negedge clk);
            reset = 0;
        end
    endtask

    // Main test sequence
    initial begin

        $dumpfile("traffic_light.vcd");
        $dumpvars(0, traffic_light_tb);

        pass_count = 0;
        fail_count = 0;

        reset = 1;

        $display("\nTraffic Light Controller Testbench");
        $display("----------------------------------");

        // Initial reset
        @(posedge clk);
        #1;

        if ((a === 3'b100) && (b === 3'b100)) begin
            pass_count = pass_count + 1;
            $display("PASS | Initial reset");
        end
        else begin
            fail_count = fail_count + 1;
            $display("FAIL | Initial reset");
        end

        @(negedge clk);
        reset = 0;

        // First complete traffic light cycle

        // Road A green
        check_light(3'b001, 3'b100, 5);

        // Road A yellow
        check_light(3'b010, 3'b100, 2);

        // Both roads red
        check_light(3'b100, 3'b100, 1);

        // Road B green
        check_light(3'b100, 3'b001, 5);

        // Road B yellow
        check_light(3'b100, 3'b010, 2);

        // Both roads red
        check_light(3'b100, 3'b100, 1);

        // Check another complete cycle
        check_light(3'b001, 3'b100, 5);
        check_light(3'b010, 3'b100, 2);
        check_light(3'b100, 3'b100, 1);
        check_light(3'b100, 3'b001, 5);
        check_light(3'b100, 3'b010, 2);
        check_light(3'b100, 3'b100, 1);

        // Check reset during operation
        apply_reset;

        // Check that operation starts again
        check_light(3'b001, 3'b100, 5);

        // Final result
        $display("\n----------------------------------");
        $display("Simulation Summary");
        $display("Total Passed : %0d", pass_count);
        $display("Total Failed : %0d", fail_count);
        $display("----------------------------------");

        if (fail_count == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: TEST FAILED");

        $finish;
    end

endmodule
