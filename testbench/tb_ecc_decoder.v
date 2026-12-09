
`timescale 1ns/1ps

module tb_ecc_decoder;

    reg [7:0] data_in;
    wire [12:0] encoded_data;

    reg [12:0] fault_mask;
    wire [12:0] received_data;

    wire [7:0] data_out;
    wire [3:0] syndrome;
    wire single_error;
    wire double_error;

    integer passed;
    integer failed;

    ecc_encoder encoder (
        .data_in(data_in),
        .code_out(encoded_data)
    );

    assign received_data =
        encoded_data ^ fault_mask;

    ecc_decoder decoder (
        .code_in(received_data),
        .data_out(data_out),
        .syndrome(syndrome),
        .single_error(single_error),
        .double_error(double_error)
    );

    task check_result;
        input expected_single;
        input expected_double;

        begin
            #10;

            $display(
                "Input=%h Output=%h Syndrome=%d Single=%b Double=%b",
                data_in, data_out, syndrome,
                single_error, double_error
            );

            if ((single_error === expected_single) &&
                (double_error === expected_double) &&
                (expected_double ||
                 (data_out === data_in))) begin

                $display("TEST PASSED");
                passed = passed + 1;

            end

            else begin

                $display("TEST FAILED");
                failed = failed + 1;

            end
        end
    endtask

    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0, tb_ecc_decoder);

        passed = 0;
        failed = 0;

        data_in = 8'hB2;

        // Test 1: No error
        fault_mask = 13'h0000;
        check_result(0, 0);

        // Test 2: Single-bit error
        fault_mask = 13'h0040;
        check_result(1, 0);

        // Test 3: Hamming parity bit error
        fault_mask = 13'h0001;
        check_result(1, 0);

        // Test 4: Overall parity error
        fault_mask = 13'h1000;
        check_result(1, 0);

        // Test 5: Double-bit error
        fault_mask = 13'h0014;
        check_result(0, 1);

        $display("--------------------");
        $display("Passed = %0d", passed);
        $display("Failed = %0d", failed);

        $finish;

    end

endmodule
