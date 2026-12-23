
`timescale 1ns/1ps

module rom_tb;

    reg [3:0] addr;
    wire [7:0] data_out;

    integer errors;

    rom uut (
        .addr(addr),
        .data_out(data_out)
    );

    task check_data;
        input [3:0] address;
        input [7:0] expected;
        begin
            addr = address;
            #10;

            if (data_out !== expected) begin
                $display("FAIL: Address=%0d Expected=%h Got=%h",
                         address, expected, data_out);
                errors = errors + 1;
            end
            else begin
                $display("PASS: Address=%0d Data=%h",
                         address, data_out);
            end
        end
    endtask

    initial begin
        addr = 0;
        errors = 0;

        $dumpfile("rom.vcd");
        $dumpvars(0, rom_tb);

        check_data(4'd0, 8'hA5);
        check_data(4'd1, 8'h3C);
        check_data(4'd2, 8'hF0);
        check_data(4'd3, 8'h55);
        check_data(4'd4, 8'hAA);
        check_data(4'd5, 8'h12);
        check_data(4'd6, 8'h34);
        check_data(4'd7, 8'h78);
        check_data(4'd8, 8'h9B);
        check_data(4'd9, 8'hCD);
        check_data(4'd10, 8'hEF);
        check_data(4'd11, 8'h11);
        check_data(4'd12, 8'h22);
        check_data(4'd13, 8'h44);
        check_data(4'd14, 8'h66);
        check_data(4'd15, 8'h88);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
