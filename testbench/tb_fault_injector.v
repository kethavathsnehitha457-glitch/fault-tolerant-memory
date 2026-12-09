`timescale 1ns/1ps

module tb_fault_injector;

    reg [12:0] data_in;
    reg [12:0] fault_mask;
    reg fault_en;

    wire [12:0] data_out;

    integer passed;
    integer failed;

    fault_injector dut (

        .data_in(data_in),
        .fault_mask(fault_mask),
        .fault_en(fault_en),
        .data_out(data_out)

    );

    task check_result;

        input [12:0] expected;

        begin

            #10;

            $display(
                "Input=%h Mask=%h Enable=%b Output=%h Expected=%h",
                data_in, fault_mask, fault_en,
                data_out, expected
            );

            if (data_out === expected) begin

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
        $dumpvars(0, tb_fault_injector);

        passed = 0;
        failed = 0;

        data_in = 13'h0B92;

        // Test 1: Fault injection disabled

        fault_en = 0;
        fault_mask = 13'h0040;
        check_result(13'h0B92);

        // Test 2: Enabled, but no error

        fault_en = 1;
        fault_mask = 13'h0000;
        check_result(13'h0B92);

        // Test 3: Single-bit error

        fault_mask = 13'h0040;
        check_result(13'h0BD2);

        // Test 4: Double-bit error

        fault_mask = 13'h0014;
        check_result(13'h0B86);

        // Test 5: Overall parity error

        fault_mask = 13'h1000;
        check_result(13'h1B92);

        // Test 6: Flip all 13 bits

        fault_mask = 13'h1FFF;
        check_result(13'h146D);

        // Test 7: Disable fault injection again

        fault_en = 0;
        check_result(13'h0B92);

        $display("--------------------");
        $display("Passed = %0d", passed);
        $display("Failed = %0d", failed);

        $finish;

    end

endmodule