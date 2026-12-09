
`timescale 1ns/1ps

module tb_ecc_encoder;

    reg [7:0] data_in;
    wire [12:0] code_out;

    ecc_encoder dut (
        .data_in(data_in),
        .code_out(code_out)
    );

    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0, tb_ecc_encoder);

        $monitor("Time=%0t Data=%b Encoded=%b",
                  $time, data_in, code_out);

        data_in = 8'b10110010;
        #10;

        data_in = 8'b00000000;
        #10;

        data_in = 8'b11111111;
        #10;

        data_in = 8'b10101010;
        #10;

        data_in = 8'b01010101;
        #10;

        $finish;

    end

endmodule
