`timescale 1ns/1ps

module pulse_synchronizer (
    input wire src_clk,
    input wire dst_clk,
    input wire rst,
    input wire src_pulse,
    output reg dst_pulse
);

    reg src_toggle;

    reg sync_stage1;
    reg sync_stage2;
    reg sync_stage2_d;

    // Toggle whenever a pulse arrives
    always @(posedge src_clk or posedge rst) begin
        if (rst)
            src_toggle <= 0;
        else if (src_pulse)
            src_toggle <= ~src_toggle;
    end

    // Synchronize toggle into destination clock domain
    always @(posedge dst_clk or posedge rst) begin
        if (rst) begin
            sync_stage1 <= 0;
            sync_stage2 <= 0;
            sync_stage2_d <= 0;
            dst_pulse <= 0;
        end
        else begin
            sync_stage1 <= src_toggle;
            sync_stage2 <= sync_stage1;
            sync_stage2_d <= sync_stage2;

            dst_pulse <= sync_stage2 ^ sync_stage2_d;
        end
    end

endmodule