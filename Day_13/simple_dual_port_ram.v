
module simple_dual_port_ram (
    input wire clk,

    // Write port (Port A)
    input wire wr_en,
    input wire [3:0] wr_addr,
    input wire [7:0] wr_data,

    // Read port (Port B)
    input wire [3:0] rd_addr,
    output reg [7:0] rd_data
);

    reg [7:0] mem [0:15];

    // Write operation
    always @(posedge clk) begin
        if (wr_en)
            mem[wr_addr] <= wr_data;
    end

    // Read operation
    always @(posedge clk) begin
        rd_data <= mem[rd_addr];
    end

endmodule
