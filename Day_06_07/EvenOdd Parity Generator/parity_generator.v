module parity_generator #(parameter N=4)
(
    input [N-1:0] a,
    output even,odd
);

    assign even = ^a;
    assign odd = ~even;

endmodule