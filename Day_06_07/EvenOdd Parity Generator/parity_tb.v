`timescale 1ns/1ps

module parity_tb;

    reg [3:0] a;
    reg p;

    wire even,odd;
    wire even_error,odd_error;

    integer i;

    parity_generator g1(a,even,odd);
    parity_checker c1(a,p,even_error,odd_error);

    initial begin

        for(i=0; i<16; i=i+1) begin

            a = i;
            #10;

            p = even;
            #10;

            $display("a=%b Even=%b Error=%b",
                      a,even,even_error);

            p = odd;
            #10;

            $display("a=%b Odd=%b Error=%b",
                      a,odd,odd_error);

        end

        a = 4'b1011;
        #10;

        p = ~even;
        #10;

        $display("Wrong even parity: Error=%b",
                  even_error);

        p = ~odd;
        #10;

        $display("Wrong odd parity: Error=%b",
                  odd_error);

        $finish;

    end

endmodule