`timescale 1ns/1ps

module mux_tb;

    reg [3:0] d;
    reg [1:0] sel;

    wire y1,y2,y3;

    integer i,j;

    mux_assign m1(d,sel,y1);
    mux_if_else m2(d,sel,y2);
    mux_case m3(d,sel,y3);

    initial begin

        for(i=0; i<16; i=i+1) begin

            d = i;

            for(j=0; j<4; j=j+1) begin

                sel = j;
                #10;

                $display("d=%b sel=%b y1=%b y2=%b y3=%b",
                         d,sel,y1,y2,y3);

                if(y1 !== d[sel] || y2 !== d[sel] ||
                   y3 !== d[sel])
                    $display("Error");

            end

        end

        $finish;

    end

endmodule