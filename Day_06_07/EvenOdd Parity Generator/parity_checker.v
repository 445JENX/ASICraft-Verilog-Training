module parity_checker #(parameter N=4)
(
    input [N-1:0] a,
    input p,
    output even_error,odd_error
);

    assign even_error = ^{a,p};

    assign odd_error = ~^{a,p};

endmodule