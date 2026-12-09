`timescale 1ns/1ps

module tb_ecc_exhaustive;

    reg [7:0] data_in;

    wire [12:0] encoded_data;

    reg [12:0] fault_mask;

    wire [12:0] corrupted_data;

    wire [7:0] data_out;

    wire [3:0] syndrome;

    wire single_error;
    wire double_error;

    integer d;
    integer i;
    integer j;

    integer no_error_passed;
    integer single_error_passed;
    integer double_error_passed;

    integer failed;
    integer total_tests;

    // ECC Encoder

    ecc_encoder encoder (

        .data_in(data_in),
        .code_out(encoded_data)

    );

    // Fault Injector

    fault_injector injector (

        .data_in(encoded_data),
        .fault_mask(fault_mask),
        .fault_en(1'b1),
        .data_out(corrupted_data)

    );

    // ECC Decoder

    ecc_decoder decoder (

        .code_in(corrupted_data),
        .data_out(data_out),
        .syndrome(syndrome),
        .single_error(single_error),
        .double_error(double_error)

    );

    initial begin

        no_error_passed = 0;
        single_error_passed = 0;
        double_error_passed = 0;

        failed = 0;
        total_tests = 0;

        data_in = 0;
        fault_mask = 0;

        $display("================================");
        $display("EXHAUSTIVE ECC VERIFICATION");
        $display("================================");

        // =================================
        // TEST 1: ALL NO-ERROR CASES
        // =================================

        $display("Testing all no-error cases...");

        for (d = 0; d < 256; d = d + 1) begin

            data_in = d;

            fault_mask = 13'b0;

            #1;

            total_tests = total_tests + 1;

            if (

                (data_out === data_in) &&
                (single_error === 1'b0) &&
                (double_error === 1'b0) &&
                (syndrome === 4'd0)

            ) begin

                no_error_passed =
                    no_error_passed + 1;

            end

            else begin

                failed = failed + 1;

                $display(
                    "NO ERROR TEST FAILED: Data=%h",
                    data_in
                );

            end

        end

        // =================================
        // TEST 2: ALL SINGLE-BIT ERRORS
        // =================================

        $display("Testing all single-bit errors...");

        for (d = 0; d < 256; d = d + 1) begin

            data_in = d;

            for (i = 0; i < 13; i = i + 1) begin

                fault_mask = 13'b1 << i;

                #1;

                total_tests = total_tests + 1;

                if (

                    (data_out === data_in) &&
                    (single_error === 1'b1) &&
                    (double_error === 1'b0) &&
                    (syndrome ===
                        ((i == 12) ? 4'd0 :
                         (i[3:0] + 4'd1)))

                ) begin

                    single_error_passed =
                        single_error_passed + 1;

                end

                else begin

                    failed = failed + 1;

                    $display(
                        "SINGLE ERROR FAILED: Data=%h Bit=%d",
                        data_in, i
                    );

                end

            end

        end

        // =================================
        // TEST 3: ALL DOUBLE-BIT ERRORS
        // =================================

        $display("Testing all double-bit errors...");

        for (d = 0; d < 256; d = d + 1) begin

            data_in = d;

            for (i = 0; i < 13; i = i + 1) begin

                for (j = i + 1; j < 13; j = j + 1) begin

                    fault_mask =
                        (13'b1 << i) |
                        (13'b1 << j);

                    #1;

                    total_tests = total_tests + 1;

                    if (

                        (single_error === 1'b0) &&
                        (double_error === 1'b1)

                    ) begin

                        double_error_passed =
                            double_error_passed + 1;

                    end

                    else begin

                        failed = failed + 1;

                        $display(
                            "DOUBLE ERROR FAILED: Data=%h Bits=%d,%d",
                            data_in, i, j
                        );

                    end

                end

            end

        end

        // =================================
        // FINAL RESULTS
        // =================================

        $display("================================");
        $display("FINAL EXHAUSTIVE TEST RESULTS");
        $display("================================");

        $display(
            "No Error Tests Passed     = %0d",
            no_error_passed
        );

        $display(
            "Single Error Tests Passed = %0d",
            single_error_passed
        );

        $display(
            "Double Error Tests Passed = %0d",
            double_error_passed
        );

        $display(
            "Total Tests               = %0d",
            total_tests
        );

        $display(
            "Total Passed              = %0d",
            no_error_passed +
            single_error_passed +
            double_error_passed
        );

        $display(
            "Total Failed              = %0d",
            failed
        );

        if ((failed == 0) &&
            (total_tests == 23552))

            $display("EXHAUSTIVE VERIFICATION PASSED");

        else

            $display("EXHAUSTIVE VERIFICATION FAILED");

        $display("================================");

        $finish;

    end

endmodule