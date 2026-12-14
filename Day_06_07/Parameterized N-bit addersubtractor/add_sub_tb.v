`timescale 1ns/1ps

module add_sub_tb;

    reg [3:0] a,b;
    reg sub;
    wire [3:0] y;
    wire carry;

    add_sub #(.N(4)) a1(a,b,sub,y,carry);

    initial begin

        $monitor("a=%d b=%d sub=%b y=%d carry=%b",
                  a,b,sub,y,carry);

        a=5;  b=3; sub=0; #10;
        a=10; b=4; sub=0; #10;
        a=15; b=1; sub=0; #10;

        a=5;  b=3; sub=1; #10;
        a=3;  b=5; sub=1; #10;
        a=8;  b=8; sub=1; #10;

        $finish;

    end

endmodule