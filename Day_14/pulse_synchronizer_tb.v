`timescale 1ns/1ps

module pulse_synchronizer_tb;

    reg src_clk;
    reg dst_clk;
    reg rst;
    reg src_pulse;

    wire dst_pulse;

    integer received_pulses;
    integer expected_pulses;
    integer errors;

    pulse_synchronizer uut (
        .src_clk(src_clk),
        .dst_clk(dst_clk),
        .rst(rst),
        .src_pulse(src_pulse),
        .dst_pulse(dst_pulse)
    );

    // Source clock: 14 ns period
    always #7 src_clk = ~src_clk;

    // Destination clock: 10 ns period
    always #5 dst_clk = ~dst_clk;

    // Count pulses received in destination domain
    always @(posedge dst_clk) begin
        if (rst)
            received_pulses <= 0;
        else if (dst_pulse)
            received_pulses <= received_pulses + 1;
    end

    // Generate one-cycle source pulses
    task send_pulse;
        begin
            @(negedge src_clk);
            src_pulse = 1;

            @(negedge src_clk);
            src_pulse = 0;
        end
    endtask

    initial begin
        src_clk = 0;
        dst_clk = 0;
        rst = 1;
        src_pulse = 0;

        received_pulses = 0;
        expected_pulses = 5;
        errors = 0;

        $dumpfile("pulse_synchronizer.vcd");
        $dumpvars(0, pulse_synchronizer_tb);

        // Reset
        #20;
        rst = 0;

        // Send five separate pulses
        send_pulse();
        repeat (5) @(posedge src_clk);

        send_pulse();
        repeat (5) @(posedge src_clk);

        send_pulse();
        repeat (5) @(posedge src_clk);

        send_pulse();
        repeat (5) @(posedge src_clk);

        send_pulse();

        // Allow all pulses to reach destination
        repeat (10) @(posedge dst_clk);
        #2;

        if (received_pulses == expected_pulses) begin
            $display("PASS: All 5 pulses received correctly");
        end
        else begin
            $display("FAIL: Expected %0d pulses, received %0d",
                     expected_pulses, received_pulses);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("ALL PULSE SYNCHRONIZER TESTS PASSED");
        else
            $display("PULSE SYNCHRONIZER TESTS FAILED");

        $finish;
    end

endmodule