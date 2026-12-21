module vending_machine_tb;

reg clk, reset;
reg [1:0] coin;
wire dispense, change;

vending_machine uut(clk, reset, coin, dispense, change);

always #5 clk = ~clk;

initial
begin
    clk = 0;
    reset = 1;
    coin = 0;

    #10 reset = 0;

    #10 coin = 2'b01;
    #10 coin = 2'b10;
    #10 coin = 2'b00;

    #10 coin = 2'b10;
    #10 coin = 2'b10;
    #10 coin = 2'b00;

    #20 $finish;
end

endmodule