module top_module(input a,b,output cout,sum);

    xor x1(sum,a,b);
    and a1(cout,a,b);

endmodule