`timescale 1ns/1ps

module priority_encoder_tb;

    reg [3:0] a;
    wire [1:0] y;
    wire valid;

    reg [1:0] expected;
    integer i;

    priority_encoder p1(a,y,valid);

    initial begin

        for(i=0; i<16; i=i+1) begin

            a = i;

            if(a[3])
                expected = 3;
            else if(a[2])
                expected = 2;
            else if(a[1])
                expected = 1;
            else
                expected = 0;

            #10;

            $display("a=%b y=%b valid=%b",a,y,valid);

            if(y !== expected || valid !== (|a))
                $display("Error");

        end

        $finish;

    end

endmodule