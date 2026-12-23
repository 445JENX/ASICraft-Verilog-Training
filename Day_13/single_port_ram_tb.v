
`timescale 1ns/1ps

module single_port_ram_tb;

    reg clk;
    reg we;
    reg [3:0] addr;
    reg [7:0] data_in;
    wire [7:0] data_out;

    integer errors;

    single_port_ram uut (
        .clk(clk),
        .we(we),
        .addr(addr),
        .data_in(data_in),
        .data_out(data_out)
    );

    always #5 clk = ~clk;

    task write_data;
        input [3:0] address;
        input [7:0] value;
        begin
            @(negedge clk);
            we = 1;
            addr = address;
            data_in = value;
            @(posedge clk);
            #1;
            $display("WRITE: Address=%0d Data=%h", address, value);
        end
    endtask

    task read_data;
        input [3:0] address;
        input [7:0] expected;
        begin
            @(negedge clk);
            we = 0;
            addr = address;
            @(posedge clk);
            #1;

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
        clk = 0;
        we = 0;
        addr = 0;
        data_in = 0;
        errors = 0;

        $dumpfile("single_port_ram.vcd");
        $dumpvars(0, single_port_ram_tb);

        // Write data into different locations
        write_data(4'd0, 8'hA5);
        write_data(4'd1, 8'h3C);
        write_data(4'd5, 8'hF0);
        write_data(4'd10, 8'h55);
        write_data(4'd15, 8'hAA);

        // Read back the stored data
        read_data(4'd0, 8'hA5);
        read_data(4'd1, 8'h3C);
        read_data(4'd5, 8'hF0);
        read_data(4'd10, 8'h55);
        read_data(4'd15, 8'hAA);

        // Overwrite an existing location
        write_data(4'd1, 8'h77);
        read_data(4'd1, 8'h77);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
