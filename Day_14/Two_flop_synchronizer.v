
`timescale 1ns/1ps

module two_flop_synchronizer (
    input wire clk,
    input wire rst,
    input wire async_in,
    output wire sync_out
);

    reg sync_stage1;
    reg sync_stage2;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            sync_stage1 <= 0;
            sync_stage2 <= 0;
        end
        else begin
            sync_stage1 <= async_in;
            sync_stage2 <= sync_stage1;
        end
    end

    assign sync_out = sync_stage2;

endmodule
