
module rom (
    input wire [3:0] addr,
    output reg [7:0] data_out
);

    reg [7:0] mem [0:15];

    initial begin
        $readmemh("rom_data.hex", mem);
    end

    always @(*) begin
        data_out = mem[addr];
    end

endmodule

module rom (
    input wire [3:0] addr,
    output reg [7:0] data_out
);

    reg [7:0] mem [0:15];

    initial begin
        $readmemh("rom_data.hex", mem);
    end

    always @(*) begin
        data_out = mem[addr];
    end

endmodule
