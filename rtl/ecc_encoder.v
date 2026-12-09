`timescale 1ns/1ps
module ecc_encoder (

    input wire [7:0] data_in,
    output wire [12:0] code_out

);

    wire p1, p2, p4, p8, p0;

    // Calculate Hamming parity bits

    assign p1 = data_in[0] ^ data_in[1] ^
                data_in[3] ^ data_in[4] ^
                data_in[6];

    assign p2 = data_in[0] ^ data_in[2] ^
                data_in[3] ^ data_in[5] ^
                data_in[6];

    assign p4 = data_in[1] ^ data_in[2] ^
                data_in[3] ^ data_in[7];

    assign p8 = data_in[4] ^ data_in[5] ^
                data_in[6] ^ data_in[7];

    // Arrange the Hamming codeword

    assign code_out[0]  = p1;
    assign code_out[1]  = p2;
    assign code_out[2]  = data_in[0];
    assign code_out[3]  = p4;
    assign code_out[4]  = data_in[1];
    assign code_out[5]  = data_in[2];
    assign code_out[6]  = data_in[3];
    assign code_out[7]  = p8;
    assign code_out[8]  = data_in[4];
    assign code_out[9]  = data_in[5];
    assign code_out[10] = data_in[6];
    assign code_out[11] = data_in[7];

    // Calculate overall parity

    assign p0 = ^code_out[11:0];

    assign code_out[12] = p0;

endmodule
