module traffic_light(input clk,reset,
                     output reg [2:0] a,b);

    reg [2:0] state;
    integer count;

    always @(posedge clk) begin

        if(reset) begin
            state <= 5;
            count <= 0;
        end

        else begin

            count <= count+1;

            case(state)

                0: if(count == 4) begin
                    state <= 1;
                    count <= 0;
                end

                1: if(count == 1) begin
                    state <= 2;
                    count <= 0;
                end

                2: begin
                    state <= 3;
                    count <= 0;
                end

                3: if(count == 4) begin
                    state <= 4;
                    count <= 0;
                end

                4: if(count == 1) begin
                    state <= 5;
                    count <= 0;
                end

                5: begin
                    state <= 0;
                    count <= 0;
                end

                default: begin
                    state <= 5;
                    count <= 0;
                end

            endcase
        end
    end

    always @(*) begin

        case(state)

            0: begin a=3'b001; b=3'b100; end
            1: begin a=3'b010; b=3'b100; end
            2: begin a=3'b100; b=3'b100; end
            3: begin a=3'b100; b=3'b001; end
            4: begin a=3'b100; b=3'b010; end
            5: begin a=3'b100; b=3'b100; end

            default: begin a=3'b100; b=3'b100; end

        endcase
    end

endmodulemodule traffic_light(input clk,reset,
                     output reg [2:0] a,b);

    reg [2:0] state;
    integer count;

    always @(posedge clk) begin

        if(reset) begin
            state <= 5;
            count <= 0;
        end

        else begin

            count <= count+1;

            case(state)

                0: if(count == 4) begin
                    state <= 1;
                    count <= 0;
                end

                1: if(count == 1) begin
                    state <= 2;
                    count <= 0;
                end

                2: begin
                    state <= 3;
                    count <= 0;
                end

                3: if(count == 4) begin
                    state <= 4;
                    count <= 0;
                end

                4: if(count == 1) begin
                    state <= 5;
                    count <= 0;
                end

                5: begin
                    state <= 0;
                    count <= 0;
                end

                default: begin
                    state <= 5;
                    count <= 0;
                end

            endcase
        end
    end

    always @(*) begin

        case(state)

            0: begin a=3'b001; b=3'b100; end
            1: begin a=3'b010; b=3'b100; end
            2: begin a=3'b100; b=3'b100; end
            3: begin a=3'b100; b=3'b001; end
            4: begin a=3'b100; b=3'b010; end
            5: begin a=3'b100; b=3'b100; end

            default: begin a=3'b100; b=3'b100; end

        endcase
    end

endmodule