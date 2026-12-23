
`timescale 1ns/1ps

module button_debouncer #(
    parameter DEBOUNCE_CYCLES = 5
)(
    input wire clk,
    input wire rst,
    input wire button_in,
    output reg button_out
);

    reg [31:0] counter;

    always @(posedge clk) begin
        if (rst) begin
            counter <= 0;
            button_out <= 0;
        end
        else begin
            if (button_in == button_out) begin
                counter <= 0;
            end
            else begin
                if (counter == DEBOUNCE_CYCLES - 1) begin
                    button_out <= button_in;
                    counter <= 0;
                end
                else begin
                    counter <= counter + 1'b1;
                end
            end
        end
    end

endmodule
