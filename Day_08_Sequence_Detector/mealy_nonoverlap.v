module mealy_nonoverlap(
    input clk, rst, din,
    output reg dout
);

reg [1:0] state;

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
               state <= 0;
           else
               state <= 2;

        default: state <= 0;

        endcase
    end
end

always @(*)
begin
    dout = 0;

    if(state == 3 && din == 1)
        dout = 1;
end

endmodule
