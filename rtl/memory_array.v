`timescale 1ns/1ps

module memory_array (

    input wire clk,

    input wire write_en,
    input wire read_en,

    input wire [3:0] addr,

    input wire [12:0] data_in,

    output reg [12:0] data_out

);

    // Create 16 memory locations
    // Each location stores 13 bits

    reg [12:0] mem [0:15];

    always @(posedge clk) begin

        // Write operation

        if (write_en) begin
            mem[addr] <= data_in;
        end

        // Read operation

        if (read_en) begin
            data_out <= mem[addr];
        end

    end

endmodule