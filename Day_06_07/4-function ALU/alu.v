module alu #(parameter N=4)
(
    input [N-1:0] a,b,
    input [1:0] sel,
    output reg [N-1:0] y,
    output reg carry,overflow,
    output zero
);

    localparam ADD = 2'b00;
    localparam SUB = 2'b01;
    localparam AND = 2'b10;
    localparam OR  = 2'b11;

    always @(*) begin

        y = 0;
        carry = 0;
        overflow = 0;

        case(sel)

            ADD: begin
                {carry,y} = {1'b0,a} + {1'b0,b};

                overflow = ~(a[N-1] ^ b[N-1]) &
                            (a[N-1] ^ y[N-1]);
            end

            SUB: begin
                {carry,y} = {1'b0,a} +
                            {1'b0,~b} + 1'b1;

                overflow = (a[N-1] ^ b[N-1]) &
                           (a[N-1] ^ y[N-1]);
            end

            AND: y = a & b;

            OR: y = a | b;

            default: y = 0;

        endcase

    end

    assign zero = (y == 0);

endmodule