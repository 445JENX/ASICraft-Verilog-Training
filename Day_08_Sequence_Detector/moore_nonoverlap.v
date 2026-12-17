module moore_nonoverlap(
    input clk, rst, din,
    output reg dout
);

reg [2:0] state;

always @(posedge clk)
begin
    if(rst)
        state <= 0;
    else
    begin
        case(state)

        0: if(din)
               state <= 1;
           else
               state <= 0;

        1: if(din)
               state <= 1;
           else
               state <= 2;

        2: if(din)
               state <= 3;
           else
               state <= 0;

        3: if(din)
               state <= 4;
           else
               state <= 2;

        4: if(din)
               state <= 1;
           else
               state <= 0;

        default: state <= 0;

        endcase
    end
end

always @(*)
begin
    if(state == 4)
        dout = 1;
    else
        dout = 0;
end

endmodule
