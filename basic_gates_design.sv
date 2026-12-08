
`timescale 1ns/1ps

module basic_gates_tb;

    reg a, b;

    wire y_and, y_or, y_not;
    wire y_nand, y_nor, y_xor, y_xnor;

    basic_gates uut(
        a, b, y_and, y_or, y_not,
        y_nand, y_nor, y_xor, y_xnor
    );

    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0, basic_gates_tb);

        a = 0; b = 0; #10;
        a = 0; b = 1; #10;
        a = 1; b = 0; #10;
        a = 1; b = 1; #10;

        $finish;

    end

endmodule
