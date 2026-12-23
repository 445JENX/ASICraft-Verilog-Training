
`timescale 1ns/1ps

module synchronous_fifo_tb;

    reg clk;
    reg rst;
    reg wr_en;
    reg rd_en;
    reg [7:0] data_in;

    wire [7:0] data_out;
    wire full;
    wire empty;
    wire [3:0] count;

    synchronous_fifo uut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty),
        .count(count)
    );

    // Reference model
    reg [7:0] model_mem [0:7];
    integer model_wr_ptr;
    integer model_rd_ptr;
    integer model_count;

    integer errors;
    integer i;
    reg [7:0] expected_data;
    reg read_accepted;
    reg write_accepted;

    always #5 clk = ~clk;

    task check_status;
        begin
            if (count !== model_count ||
                full !== (model_count == 8) ||
                empty !== (model_count == 0)) begin

                $display("FAIL: FIFO status mismatch");
                $display("Expected count=%0d full=%b empty=%b",
                         model_count, model_count == 8,
                         model_count == 0);
                $display("Got count=%0d full=%b empty=%b",
                         count, full, empty);

                errors = errors + 1;
            end
        end
    endtask

    task fifo_cycle;
        input write_request;
        input read_request;
        input [7:0] write_value;

        begin
            @(negedge clk);

            wr_en = write_request;
            rd_en = read_request;
            data_in = write_value;

            write_accepted = write_request && (model_count < 8);
            read_accepted = read_request && (model_count > 0);

            if (write_accepted && read_accepted)
                expected_data = model_mem[model_rd_ptr];
            else if (read_accepted)
                expected_data = model_mem[model_rd_ptr];

            @(posedge clk);

            if (read_accepted) begin
                model_rd_ptr = (model_rd_ptr + 1) % 8;
            end

            if (write_accepted) begin
                model_mem[model_wr_ptr] = write_value;
                model_wr_ptr = (model_wr_ptr + 1) % 8;
            end

            if (write_accepted && !read_accepted)
                model_count = model_count + 1;
            else if (read_accepted && !write_accepted)
                model_count = model_count - 1;

            #1;

            check_status;

            if (read_accepted && data_out !== expected_data) begin
                $display("FAIL: Read expected=%h Got=%h",
                         expected_data, data_out);
                errors = errors + 1;
            end

            if (!read_accepted && !write_accepted &&
                data_out !== expected_data &&
                model_count == 0) begin
                // No read is expected in this cycle.
            end

        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        errors = 0;
        model_wr_ptr = 0;
        model_rd_ptr = 0;
        model_count = 0;
        expected_data = 0;

        $dumpfile("synchronous_fifo.vcd");
        $dumpvars(0, synchronous_fifo_tb);

        // Reset
        repeat (2) @(posedge clk);
        #1;
        rst = 0;
        check_status;

        $display("\n--- Writing data ---");

        fifo_cycle(1, 0, 8'h11);
        fifo_cycle(1, 0, 8'h22);
        fifo_cycle(1, 0, 8'h33);
        fifo_cycle(1, 0, 8'h44);
        fifo_cycle(1, 0, 8'h55);
        fifo_cycle(1, 0, 8'h66);
        fifo_cycle(1, 0, 8'h77);
        fifo_cycle(1, 0, 8'h88);

        $display("\n--- Testing write when full ---");
        fifo_cycle(1, 0, 8'h99);

        $display("\n--- Reading data ---");

        fifo_cycle(0, 1, 0);
        fifo_cycle(0, 1, 0);
        fifo_cycle(0, 1, 0);
        fifo_cycle(0, 1, 0);

        $display("\n--- Testing simultaneous read and write ---");
        fifo_cycle(1, 1, 8'hA1);
        fifo_cycle(1, 1, 8'hB2);

        $display("\n--- Draining FIFO ---");

        while (model_count > 0)
            fifo_cycle(0, 1, 0);

        $display("\n--- Testing read when empty ---");
        fifo_cycle(0, 1, 0);

        $display("\n--- Testing pointer wraparound ---");

        fifo_cycle(1, 0, 8'hC1);
        fifo_cycle(1, 0, 8'hC2);
        fifo_cycle(0, 1, 0);
        fifo_cycle(1, 0, 8'hC3);
        fifo_cycle(0, 1, 0);
        fifo_cycle(0, 1, 0);

        if (errors == 0)
            $display("\nALL FIFO TESTS PASSED");
        else
            $display("\nFIFO TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
