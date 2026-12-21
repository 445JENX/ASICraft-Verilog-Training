module vending_machine(clk, reset, coin, dispense, change);

input clk, reset;
input [1:0] coin;
output reg dispense, change;

reg [1:0] state, next_state;

parameter S0 = 2'b00,
          S1 = 2'b01,
          S2 = 2'b10;

always @(posedge clk or posedge reset)
begin
    if(reset)
        state <= S0;
    else
        state <= next_state;
end

always @(*)
begin
    dispense = 0;
    change = 0;
    next_state = state;

    case(state)
        S0: begin
            if(coin == 2'b01)
                next_state = S1;
            else if(coin == 2'b10)
                next_state = S2;
        end

        S1: begin
            if(coin == 2'b01)
                next_state = S2;
            else if(coin == 2'b10)
            begin
                dispense = 1;
                next_state = S0;
            end
        end

        S2: begin
            if(coin == 2'b01)
            begin
                dispense = 1;
                next_state = S0;
            end
            else if(coin == 2'b10)
            begin
                dispense = 1;
                change = 1;
                next_state = S0;
            end
        end

        default: next_state = S0;
    endcase
end

endmodule