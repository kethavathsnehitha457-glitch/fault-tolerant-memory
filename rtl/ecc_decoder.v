
module ecc_decoder (

    input wire [12:0] code_in,

    output reg [7:0] data_out,
    output reg [3:0] syndrome,
    output reg single_error,
    output reg double_error

);

    reg overall_parity;
    reg [12:0] corrected_code;

    always @(*) begin

        // Calculate syndrome

        syndrome[0] = code_in[0] ^
                      code_in[2] ^
                      code_in[4] ^
                      code_in[6] ^
                      code_in[8] ^
                      code_in[10];

        syndrome[1] = code_in[1] ^
                      code_in[2] ^
                      code_in[5] ^
                      code_in[6] ^
                      code_in[9] ^
                      code_in[10];

        syndrome[2] = code_in[3] ^
                      code_in[4] ^
                      code_in[5] ^
                      code_in[6] ^
                      code_in[11];

        syndrome[3] = code_in[7] ^
                      code_in[8] ^
                      code_in[9] ^
                      code_in[10] ^
                      code_in[11];

        // Check overall parity

        overall_parity = ^code_in;

        // Default values

        corrected_code = code_in;
        single_error = 0;
        double_error = 0;

        // Single-bit error

        if (overall_parity == 1) begin

            if (syndrome == 0) begin

                corrected_code[12] =
                    ~corrected_code[12];

                single_error = 1;

            end

            else if (syndrome <= 12) begin

                corrected_code[syndrome - 1] =
                    ~corrected_code[syndrome - 1];

                single_error = 1;

            end

            else begin
                double_error = 1;
            end

        end

        // Double-bit error

        else if (syndrome != 0) begin

            double_error = 1;

        end

        // Extract original data bits

        data_out[0] = corrected_code[2];
        data_out[1] = corrected_code[4];
        data_out[2] = corrected_code[5];
        data_out[3] = corrected_code[6];
        data_out[4] = corrected_code[8];
        data_out[5] = corrected_code[9];
        data_out[6] = corrected_code[10];
        data_out[7] = corrected_code[11];

    end

endmodule
