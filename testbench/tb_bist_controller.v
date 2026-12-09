`timescale 1ns/1ps

module tb_bist_controller;

    reg clk;
    reg rst;
    reg start;

    reg [7:0] read_data;

    reg single_error;
    reg double_error;

    wire [3:0] addr;
    wire [7:0] write_data;

    wire write_en;
    wire read_en;

    wire busy;
    wire done;
    wire fail;

    wire [6:0] test_count;

    reg [7:0] mem [0:15];

    reg inject_fault;

    integer passed;
    integer failed;

    // Instantiate BIST controller

    bist_controller dut (

        .clk(clk),
        .rst(rst),
        .start(start),

        .read_data(read_data),

        .single_error(single_error),
        .double_error(double_error),

        .addr(addr),
        .write_data(write_data),

        .write_en(write_en),
        .read_en(read_en),

        .busy(busy),
        .done(done),
        .fail(fail),

        .test_count(test_count)

    );

    // Clock generation

    initial clk = 0;

    always #5 clk = ~clk;

    // Simulated memory

    always @(posedge clk) begin

        if (write_en) begin

            mem[addr] <= write_data;

        end

        if (read_en) begin

            if (inject_fault && addr == 4'd5)

                read_data <= mem[addr] ^ 8'h01;

            else

                read_data <= mem[addr];

        end

    end

    // Corrected BIST execution task

    task run_bist;

        begin

            // Allow controller to return to IDLE

            start = 0;

            repeat (2) @(negedge clk);

            // Start a new BIST operation

            start = 1;

            // Confirm that BIST has started

            wait (busy == 1'b1);

            @(negedge clk);

            start = 0;

            // Ensure previous done flag is cleared

            wait (done == 1'b0);

            // Wait for current BIST to complete

            wait (done == 1'b1);

            #1;

            $display(
                "Done=%b Fail=%b Count=%d",
                done, fail, test_count
            );

        end

    endtask

    // Main test sequence

    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0, tb_bist_controller);

        rst = 1;
        start = 0;

        read_data = 0;

        single_error = 0;
        double_error = 0;

        inject_fault = 0;

        passed = 0;
        failed = 0;

        #20;

        @(negedge clk);

        rst = 0;

        // ====================================
        // TEST 1: Healthy memory
        // ====================================

        $display("TEST 1: Healthy Memory");

        run_bist;

        if ((fail === 1'b0) &&
            (test_count === 7'd64)) begin

            $display("TEST PASSED");
            passed = passed + 1;

        end

        else begin

            $display("TEST FAILED");
            failed = failed + 1;

        end

        // ====================================
        // TEST 2: Faulty memory
        // ====================================

        $display("TEST 2: Faulty Memory");

        inject_fault = 1;

        run_bist;

        if ((fail === 1'b1) &&
            (test_count === 7'd64)) begin

            $display("TEST PASSED");
            passed = passed + 1;

        end

        else begin

            $display("TEST FAILED");
            failed = failed + 1;

        end

        // ====================================
        // TEST 3: ECC single-bit error
        // ====================================

        $display("TEST 3: ECC Single Error");

        inject_fault = 0;

        single_error = 1;
        double_error = 0;

        run_bist;

        if ((fail === 1'b1) &&
            (test_count === 7'd64)) begin

            $display("TEST PASSED");
            passed = passed + 1;

        end

        else begin

            $display("TEST FAILED");
            failed = failed + 1;

        end

        // ====================================
        // TEST 4: ECC double-bit error
        // ====================================

        $display("TEST 4: ECC Double Error");

        inject_fault = 0;

        single_error = 0;
        double_error = 1;

        run_bist;

        if ((fail === 1'b1) &&
            (test_count === 7'd64)) begin

            $display("TEST PASSED");
            passed = passed + 1;

        end

        else begin

            $display("TEST FAILED");
            failed = failed + 1;

        end

        // ====================================
        // Final simulation results
        // ====================================

        $display("--------------------");
        $display("Passed = %0d", passed);
        $display("Failed = %0d", failed);

        $finish;

    end

    // Simulation timeout protection

    initial begin

        #20000;

        $display("ERROR: Simulation timeout");

        $finish;

    end

endmodule