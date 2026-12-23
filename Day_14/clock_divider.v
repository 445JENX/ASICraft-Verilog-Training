
`timescale 1ns/1ps

module clock_divider (
    input wire clk,
    input wire rst,
    output reg clk_div2,
    output reg clk_div3,
    output reg clk_div4
);

    reg [1:0] count3;
    reg [1:0] count4;

    // Divide by 2
    always @(posedge clk) begin
        if (rst)
            clk_div2 <= 0;
        else
            clk_div2 <= ~clk_div2;
    end

    // Divide by 3
    always @(posedge clk) begin
        if (rst) begin
            count3 <= 0;
            clk_div3 <= 0;
        end
        else begin
            if (count3 == 2)
                count3 <= 0;
            else
                count3 <= count3 + 1'b1;

            if (count3 == 0)
                clk_div3 <= 1;
            else
                clk_div3 <= 0;
        end
    end

    // Divide by 4
    always @(posedge clk) begin
        if (rst) begin
            count4 <= 0;
            clk_div4 <= 0;
        end
        else begin
            if (count4 == 1) begin
                count4 <= 0;
                clk_div4 <= ~clk_div4;
            end
            else begin
                count4 <= count4 + 1'b1;
            end
        end
    end

endmodule
