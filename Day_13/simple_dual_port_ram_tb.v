
`timescale 1ns/1ps

module simple_dual_port_ram_tb;

    reg clk;
    reg wr_en;
    reg [3:0] wr_addr;
    reg [7:0] wr_data;
    reg [3:0] rd_addr;

    wire [7:0] rd_data;

    integer errors;

    simple_dual_port_ram uut (
        .clk(clk),
        .wr_en(wr_en),
        .wr_addr(wr_addr),
        .wr_data(wr_data),
        .rd_addr(rd_addr),
        .rd_data(rd_data)
    );

    always #5 clk = ~clk;

    // Write task
    task write_data;
        input [3:0] address;
        input [7:0] value;
        begin
            @(negedge clk);
            wr_en = 1;
            wr_addr = address;
            wr_data = value;

            @(posedge clk);
            #1;

            $display("WRITE: Address=%0d Data=%h",
                     address, value);
        end
    endtask

    // Read and check task
    task read_data;
        input [3:0] address;
        input [7:0] expected;
        begin
            @(negedge clk);
            wr_en = 0;
            rd_addr = address;

            @(posedge clk);
            #1;

            if (rd_data !== expected) begin
                $display("FAIL: Address=%0d Expected=%h Got=%h",
                         address, expected, rd_data);
                errors = errors + 1;
            end
            else begin
                $display("PASS: Address=%0d Data=%h",
                         address, rd_data);
            end
        end
    endtask

    initial begin
        clk = 0;
        wr_en = 0;
        wr_addr = 0;
        wr_data = 0;
        rd_addr = 0;
        errors = 0;

        $dumpfile("simple_dual_port_ram.vcd");
        $dumpvars(0, simple_dual_port_ram_tb);

        // Write data into memory
        write_data(4'd0, 8'hA5);
        write_data(4'd1, 8'h3C);
        write_data(4'd4, 8'hF0);
        write_data(4'd8, 8'h55);
        write_data(4'd15, 8'hAA);

        // Read and verify stored data
        read_data(4'd0, 8'hA5);
        read_data(4'd1, 8'h3C);
        read_data(4'd4, 8'hF0);
        read_data(4'd8, 8'h55);
        read_data(4'd15, 8'hAA);

        // Simultaneous write and read on different addresses
        @(negedge clk);
        wr_en = 1;
        wr_addr = 4'd2;
        wr_data = 8'h77;
        rd_addr = 4'd0;

        @(posedge clk);
        #1;

        if (rd_data !== 8'hA5) begin
            $display("FAIL: Simultaneous read/write test");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Simultaneous read/write test");
        end

        // Read newly written data
        read_data(4'd2, 8'h77);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
