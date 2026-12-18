`timescale 1ns/1ps

module traffic_light_tb;

    reg clk,reset;
    wire [2:0] a,b;

    traffic_light t1(clk,reset,a,b);

    initial clk=0;

    always #5 clk=~clk;

    initial begin

        $monitor("time=%0t a=%b b=%b",$time,a,b);

        reset=1;
        #10;

        reset=0;
        #330;

        $finish;

    end

endmodule