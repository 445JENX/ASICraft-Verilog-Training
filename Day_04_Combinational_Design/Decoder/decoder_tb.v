`timescale 1ns/1ps

module decoder_tb;

    reg [2:0] a;
    wire [7:0] y;

    integer i;

    decoder d1(a,y);

    initial begin

        for(i=0; i<8; i=i+1) begin

            a = i;
            #10;

            $display("a=%b y=%b",a,y);

            if(y !== (8'b00000001 << a))
                $display("Error");

        end

        $finish;

    end

endmodule