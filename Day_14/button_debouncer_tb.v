
`timescale 1ns/1ps

module button_debouncer_tb;

    reg clk;
    reg rst;
    reg button_in;

    wire button_out;

    integer errors;

    button_debouncer #(
        .DEBOUNCE_CYCLES(5)
    ) uut (
        .clk(clk),
        .rst(rst),
        .button_in(button_in),
        .button_out(button_out)
    );

    always #5 clk = ~clk;

    task wait_cycles;
        input integer cycles;
        begin
            repeat (cycles) @(posedge clk);
            #1;
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        button_in = 0;
        errors = 0;

        $dumpfile("button_debouncer.vcd");
        $dumpvars(0, button_debouncer_tb);

        wait_cycles(2);
        rst = 0;

        // Initial output should remain LOW
        wait_cycles(3);

        if (button_out !== 0) begin
            $display("FAIL: Initial output should be LOW");
            errors = errors + 1;
        end

        // Simulate button bouncing
        button_in = 1;
        wait_cycles(2);

        button_in = 0;
        wait_cycles(1);

        button_in = 1;
        wait_cycles(2);

        button_in = 0;
        wait_cycles(1);

        button_in = 1;

        // Output should not change before 5 stable cycles
        wait_cycles(4);

        if (button_out !== 0) begin
            $display("FAIL: Output changed too early");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Button bouncing filtered");
        end

        // Fifth stable cycle
        wait_cycles(1);

        if (button_out !== 1) begin
            $display("FAIL: Button press not detected");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Stable button press detected");
        end

        // Simulate bouncing during release
        button_in = 0;
        wait_cycles(2);

        button_in = 1;
        wait_cycles(1);

        button_in = 0;

        // Output should remain HIGH before 5 stable cycles
        wait_cycles(4);

        if (button_out !== 1) begin
            $display("FAIL: Output changed too early during release");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Release bouncing filtered");
        end

        // Fifth stable cycle
        wait_cycles(1);

        if (button_out !== 0) begin
            $display("FAIL: Button release not detected");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Stable button release detected");
        end

        if (errors == 0)
            $display("\nALL BUTTON DEBOUNCER TESTS PASSED");
        else
            $display("\nBUTTON DEBOUNCER TESTS FAILED: %0d errors",
                     errors);

        $finish;
    end

endmodule
