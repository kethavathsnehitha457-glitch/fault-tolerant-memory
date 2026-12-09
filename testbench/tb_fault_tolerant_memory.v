`timescale 1ns/1ps

module tb_fault_tolerant_memory;

    reg clk;
    reg rst;

    reg [3:0] addr;
    reg [7:0] data_in;

    reg write_en;
    reg read_en;

    reg fault_en;
    reg [12:0] fault_mask;

    reg bist_start;

    wire [7:0] data_out;
    wire [3:0] syndrome;

    wire single_error;
    wire double_error;

    wire bist_busy;
    wire bist_done;
    wire bist_fail;

    wire [6:0] bist_test_count;

    integer passed;
    integer failed;

    // Instantiate complete system

    fault_tolerant_memory dut (

        .clk(clk),
        .rst(rst),

        .addr(addr),
        .data_in(data_in),

        .write_en(write_en),
        .read_en(read_en),

        .fault_en(fault_en),
        .fault_mask(fault_mask),

        .bist_start(bist_start),

        .data_out(data_out),
        .syndrome(syndrome),

        .single_error(single_error),
        .double_error(double_error),

        .bist_busy(bist_busy),
        .bist_done(bist_done),
        .bist_fail(bist_fail),

        .bist_test_count(bist_test_count)

    );

    // Clock generation

    initial clk = 0;

    always #5 clk = ~clk;

    // ====================================
    // Memory write task
    // ====================================

    task write_memory;

        input [3:0] address;
        input [7:0] value;

        begin

            @(negedge clk);

            addr = address;
            data_in = value;

            write_en = 1;
            read_en = 0;

            @(negedge clk);

            write_en = 0;

        end

    endtask

    // ====================================
    // Memory read and verification task
    // ====================================

    task read_and_check;

        input [3:0] address;
        input [7:0] expected_data;

        input expected_single;
        input expected_double;

        begin

            @(negedge clk);

            addr = address;

            write_en = 0;
            read_en = 1;

            @(posedge clk);

            #1;

            $display(
                "Addr=%d Data=%h Expected=%h Syndrome=%d Single=%b Double=%b",
                address,
                data_out,
                expected_data,
                syndrome,
                single_error,
                double_error
            );

            if (
                (single_error === expected_single) &&
                (double_error === expected_double) &&
                (expected_double ||
                (data_out === expected_data))
            ) begin

                $display("TEST PASSED");
                passed = passed + 1;

            end

            else begin

                $display("TEST FAILED");
                failed = failed + 1;

            end

            @(negedge clk);

            read_en = 0;

        end

    endtask

    // ====================================
    // BIST execution task
    // ====================================

    task run_bist;

        input expected_fail;

        begin

            bist_start = 0;

            repeat (2) @(negedge clk);

            bist_start = 1;

            wait (bist_busy == 1'b1);

            @(negedge clk);

            bist_start = 0;

            wait (bist_done == 1'b0);

            wait (bist_done == 1'b1);

            #1;

            $display(
                "BIST Done=%b Fail=%b Count=%d",
                bist_done,
                bist_fail,
                bist_test_count
            );

            if (
                (bist_fail === expected_fail) &&
                (bist_test_count === 7'd64) &&
                (bist_busy === 1'b0)
            ) begin

                $display("TEST PASSED");
                passed = passed + 1;

            end

            else begin

                $display("TEST FAILED");
                failed = failed + 1;

            end

        end

    endtask

    // ====================================
    // Main test sequence
    // ====================================

    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0, tb_fault_tolerant_memory);

        rst = 1;

        addr = 0;
        data_in = 0;

        write_en = 0;
        read_en = 0;

        fault_en = 0;
        fault_mask = 0;

        bist_start = 0;

        passed = 0;
        failed = 0;

        #20;

        @(negedge clk);

        rst = 0;

        // TEST 1

        $display("TEST 1: Normal Memory Operation");

        write_memory(4'd3, 8'hB2);

        read_and_check(4'd3, 8'hB2, 0, 0);

        // TEST 2

        $display("TEST 2: Multiple Memory Addresses");

        write_memory(4'd7, 8'hAA);
        write_memory(4'd15, 8'h55);

        read_and_check(4'd7, 8'hAA, 0, 0);
        read_and_check(4'd15, 8'h55, 0, 0);

        // TEST 3

        $display("TEST 3: Single Bit Error Correction");

        fault_en = 1;
        fault_mask = 13'h0040;

        read_and_check(4'd3, 8'hB2, 1, 0);

        // TEST 4

        $display("TEST 4: Hamming Parity Error");

        fault_mask = 13'h0001;

        read_and_check(4'd3, 8'hB2, 1, 0);

        // TEST 5

        $display("TEST 5: Overall Parity Error");

        fault_mask = 13'h1000;

        read_and_check(4'd3, 8'hB2, 1, 0);

        // TEST 6

        $display("TEST 6: Double Bit Error Detection");

        fault_mask = 13'h0014;

        read_and_check(4'd3, 8'hB2, 0, 1);

        // TEST 7

        $display("TEST 7: Fault Injection Disabled");

        fault_en = 0;

        read_and_check(4'd3, 8'hB2, 0, 0);

        // TEST 8

        $display("TEST 8: Healthy Memory BIST");

        fault_en = 0;
        fault_mask = 0;

        run_bist(0);

        // TEST 9

        $display("TEST 9: BIST With Single Bit Fault");

        fault_en = 1;
        fault_mask = 13'h0040;

        run_bist(1);

        // TEST 10

        $display("TEST 10: BIST With Double Bit Fault");

        fault_en = 1;
        fault_mask = 13'h0014;

        run_bist(1);

        // TEST 11

        $display("TEST 11: Normal Operation After BIST");

        fault_en = 0;
        fault_mask = 0;

        write_memory(4'd3, 8'hC7);

        read_and_check(4'd3, 8'hC7, 0, 0);

        // Final results

        $display("==============================");
        $display("FINAL SYSTEM VERIFICATION");
        $display("Passed = %0d", passed);
        $display("Failed = %0d", failed);
        $display("==============================");

        $finish;

    end

    // Timeout protection

    initial begin

        #30000;

        $display("ERROR: Simulation timeout");

        $finish;

    end

endmodule