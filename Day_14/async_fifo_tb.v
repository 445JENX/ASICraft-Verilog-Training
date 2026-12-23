
`timescale 1ns/1ps

module async_fifo_tb;

    reg wr_clk;
    reg rd_clk;
    reg rst;

    reg wr_en;
    reg rd_en;
    reg [15:0] data_in;

    wire [15:0] data_out;
    wire full;
    wire empty;

    integer i;
    integer errors;

    async_fifo uut (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    // Write clock: 10 ns period
    always #5 wr_clk = ~wr_clk;

    // Read clock: 14 ns period
    always #7 rd_clk = ~rd_clk;

    // Write one data item
    task write_data;
        input [15:0] value;
        begin
            @(negedge wr_clk);
            wr_en = 1;
            data_in = value;

            @(posedge wr_clk);
            #1;
            wr_en = 0;
        end
    endtask

    // Read one data item
    task read_data;
        input [15:0] expected;
        begin
            @(negedge rd_clk);
            rd_en = 1;

            @(posedge rd_clk);
            #1;

            if (data_out !== expected) begin
                $display("FAIL: Expected %h, Got %h",
                         expected, data_out);
                errors = errors + 1;
            end
            else begin
                $display("PASS: Read data %h", data_out);
            end

            rd_en = 0;
        end
    endtask

    initial begin
        wr_clk = 0;
        rd_clk = 0;
        rst = 1;

        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        errors = 0;

        $dumpfile("async_fifo.vcd");
        $dumpvars(0, async_fifo_tb);

        // Apply reset
        #22;
        rst = 0;

        // Check initial empty condition
        #2;
        if (empty)
            $display("PASS: FIFO is initially empty");
        else begin
            $display("FAIL: FIFO should be empty");
            errors = errors + 1;
        end

        // Fill all 8 FIFO locations
        for (i = 0; i < 8; i = i + 1)
            write_data(16'h1000 + i);

        // Check full condition
        #2;
        if (full)
            $display("PASS: FIFO full condition detected");
        else begin
            $display("FAIL: FIFO full condition not detected");
            errors = errors + 1;
        end

        // Try writing when FIFO is full
        write_data(16'hFFFF);

        if (full)
            $display("PASS: Extra write was blocked");
        else begin
            $display("FAIL: FIFO full flag was lost");
            errors = errors + 1;
        end

        // Allow pointer synchronization
        repeat (4) @(posedge rd_clk);

        // Read all 8 values in order
        for (i = 0; i < 8; i = i + 1)
            read_data(16'h1000 + i);

        // Check empty condition
        #2;
        if (empty)
            $display("PASS: FIFO empty condition detected");
        else begin
            $display("FAIL: FIFO empty condition not detected");
            errors = errors + 1;
        end

        // Try reading when FIFO is empty
        read_data(16'h1007);

        if (empty)
            $display("PASS: Empty read was blocked");
        else begin
            $display("FAIL: FIFO empty flag was lost");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("ALL ASYNC FIFO TESTS PASSED");
        else
            $display("ASYNC FIFO TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
