`timescale 1ns/1ps

module tb_memory_array;

    reg clk;
    reg write_en;
    reg read_en;

    reg [3:0] addr;
    reg [12:0] data_in;

    wire [12:0] data_out;

    integer passed;
    integer failed;

    memory_array dut (

        .clk(clk),
        .write_en(write_en),
        .read_en(read_en),
        .addr(addr),
        .data_in(data_in),
        .data_out(data_out)

    );

    // Generate clock

    initial clk = 0;

    always #5 clk = ~clk;

    // Memory write task

    task write_memory;

        input [3:0] address;
        input [12:0] value;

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

    // Memory read and verification task

    task read_memory;

        input [3:0] address;
        input [12:0] expected;

        begin

            @(negedge clk);

            addr = address;

            write_en = 0;
            read_en = 1;

            @(posedge clk);
            #1;

            $display(
                "Address=%d Expected=%h Read=%h",
                address, expected, data_out
            );

            if (data_out === expected) begin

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

    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0, tb_memory_array);

        write_en = 0;
        read_en = 0;

        addr = 0;
        data_in = 0;

        passed = 0;
        failed = 0;

        // Write encoded data

        write_memory(4'd0, 13'h0000);
        write_memory(4'd3, 13'h0B92);
        write_memory(4'd7, 13'h0F77);
        write_memory(4'd10, 13'h1A58);
        write_memory(4'd15, 13'h152F);

        // Read and verify

        read_memory(4'd0, 13'h0000);
        read_memory(4'd3, 13'h0B92);
        read_memory(4'd7, 13'h0F77);
        read_memory(4'd10, 13'h1A58);
        read_memory(4'd15, 13'h152F);

        // Test overwriting a location

        write_memory(4'd3, 13'h1A58);
        read_memory(4'd3, 13'h1A58);

        $display("--------------------");
        $display("Passed = %0d", passed);
        $display("Failed = %0d", failed);

        $finish;

    end

endmodule