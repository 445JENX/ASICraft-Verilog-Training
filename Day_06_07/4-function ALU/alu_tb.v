`timescale 1ns/1ps

module alu_tb;

    reg [3:0] a,b;
    reg [1:0] sel;

    wire [3:0] y;
    wire carry,overflow,zero;

    reg [3:0] exp_y;
    reg exp_c,exp_o,exp_z;

    integer i,j,k;
    integer sa,sb,r;
    integer pass,fail;

    alu #(.N(4)) a1(a,b,sel,y,carry,overflow,zero);

    initial begin

        pass = 0;
        fail = 0;

        for(k=0; k<4; k=k+1) begin
            for(i=0; i<16; i=i+1) begin
                for(j=0; j<16; j=j+1) begin

                    a = i;
                    b = j;
                    sel = k;

                    sa = $signed(a);
                    sb = $signed(b);

                    exp_c = 0;
                    exp_o = 0;

                    case(sel)

                        0: begin
                            exp_y = i+j;
                            exp_c = (i+j > 15);

                            r = sa+sb;
                            exp_o = (r>7 || r<-8);
                        end

                        1: begin
                            exp_y = i-j;
                            exp_c = (i>=j);

                            r = sa-sb;
                            exp_o = (r>7 || r<-8);
                        end

                        2: exp_y = a & b;

                        3: exp_y = a | b;

                    endcase

                    exp_z = (exp_y == 0);

                    #10;

                    if(y === exp_y &&
                       carry === exp_c &&
                       overflow === exp_o &&
                       zero === exp_z) begin

                        pass = pass+1;

                    end

                    else begin

                        fail = fail+1;

                        $display("FAIL: a=%b b=%b sel=%b",
                                  a,b,sel);

                        $display("Expected=%b Actual=%b",
                                  exp_y,y);

                        $display("Expected COVZ=%b%b%b",
                                  exp_c,exp_o,exp_z);

                        $display("Actual COVZ=%b%b%b",
                                  carry,overflow,zero);

                    end

                end
            end
        end

        $display("Total PASS = %d",pass);
        $display("Total FAIL = %d",fail);

        if(fail == 0)
            $display("ALU TEST PASSED");
        else
            $display("ALU TEST FAILED");

        $finish;

    end

endmodule