module add_sub #(parameter N=4)
(
    input [N-1:0] a,b,
    input sub,
    output [N-1:0] y,
    output carry
);

    wire [N-1:0] b1;

    assign b1 = sub ? ~b : b;

    assign {carry,y} = {1'b0,a} + {1'b0,b1} + sub;

endmodule