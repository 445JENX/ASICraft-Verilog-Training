
`timescale 1ns/1ps

module edge_detector (
    input wire clk,
    input wire rst,
    input wire signal_in,
    output reg rising_edge,
    output reg falling_edge
);

    reg signal_d;

    always @(posedge clk) begin
        if (rst) begin
            signal_d <= 0;
            rising_edge <= 0;
            falling_edge <= 0;
        end
        else begin
            rising_edge <= signal_in && !signal_d;
            falling_edge <= !signal_in && signal_d;

            signal_d <= signal_in;
        end
    end

endmodule
