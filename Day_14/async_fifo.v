
`timescale 1ns/1ps

module async_fifo #(
    parameter DATA_WIDTH = 16,
    parameter ADDR_WIDTH = 3
)(
    input wire wr_clk,
    input wire rd_clk,
    input wire rst,

    input wire wr_en,
    input wire rd_en,
    input wire [DATA_WIDTH-1:0] data_in,

    output reg [DATA_WIDTH-1:0] data_out,
    output wire full,
    output wire empty
);

    localparam DEPTH = 1 << ADDR_WIDTH;

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    reg [ADDR_WIDTH:0] wr_bin;
    reg [ADDR_WIDTH:0] rd_bin;

    reg [ADDR_WIDTH:0] wr_gray;
    reg [ADDR_WIDTH:0] rd_gray;

    reg [ADDR_WIDTH:0] rd_gray_sync1;
    reg [ADDR_WIDTH:0] rd_gray_sync2;

    reg [ADDR_WIDTH:0] wr_gray_sync1;
    reg [ADDR_WIDTH:0] wr_gray_sync2;

    wire [ADDR_WIDTH:0] wr_bin_next;
    wire [ADDR_WIDTH:0] rd_bin_next;

    wire [ADDR_WIDTH:0] wr_gray_next;
    wire [ADDR_WIDTH:0] rd_gray_next;

    // Next pointer values
    assign wr_bin_next = wr_bin + (wr_en && !full);
    assign rd_bin_next = rd_bin + (rd_en && !empty);

    // Binary-to-Gray conversion
    assign wr_gray_next = (wr_bin_next >> 1) ^ wr_bin_next;
    assign rd_gray_next = (rd_bin_next >> 1) ^ rd_bin_next;

    // Full and empty detection
    assign empty = (rd_gray == wr_gray_sync2);
  
assign full = (wr_gray ==
               {~rd_gray_sync2[ADDR_WIDTH:ADDR_WIDTH-1],
                 rd_gray_sync2[ADDR_WIDTH-2:0]});
    // Write clock domain
  
    always @(posedge wr_clk or posedge rst) begin
        if (rst) begin
            wr_bin <= 0;
            wr_gray <= 0;
        end
        else if (wr_en && !full) begin
            mem[wr_bin[ADDR_WIDTH-1:0]] <= data_in;
            wr_bin <= wr_bin_next;
            wr_gray <= wr_gray_next;
        end
    end

    // Read clock domain
    always @(posedge rd_clk or posedge rst) begin
        if (rst) begin
            rd_bin <= 0;
            rd_gray <= 0;
            data_out <= 0;
        end
        else if (rd_en && !empty) begin
            data_out <= mem[rd_bin[ADDR_WIDTH-1:0]];
            rd_bin <= rd_bin_next;
            rd_gray <= rd_gray_next;
        end
    end

    // Synchronize read pointer into write domain
    always @(posedge wr_clk or posedge rst) begin
        if (rst) begin
            rd_gray_sync1 <= 0;
            rd_gray_sync2 <= 0;
        end
        else begin
            rd_gray_sync1 <= rd_gray;
            rd_gray_sync2 <= rd_gray_sync1;
        end
    end

    // Synchronize write pointer into read domain
    always @(posedge rd_clk or posedge rst) begin
        if (rst) begin
            wr_gray_sync1 <= 0;
            wr_gray_sync2 <= 0;
        end
        else begin
            wr_gray_sync1 <= wr_gray;
            wr_gray_sync2 <= wr_gray_sync1;
        end
    end

endmodule
