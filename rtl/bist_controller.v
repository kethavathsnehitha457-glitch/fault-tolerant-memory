`timescale 1ns/1ps

module bist_controller (

    input wire clk,
    input wire rst,
    input wire start,

    input wire [7:0] read_data,

    input wire single_error,
    input wire double_error,

    output reg [3:0] addr,
    output reg [7:0] write_data,

    output reg write_en,
    output reg read_en,

    output reg busy,
    output reg done,
    output reg fail,

    output reg [6:0] test_count

);

    // FSM state definitions

    localparam IDLE  = 3'd0;
    localparam WRITE = 3'd1;
    localparam READ  = 3'd2;
    localparam CHECK = 3'd3;
    localparam DONE  = 3'd4;

    reg [2:0] state;

    reg [1:0] pattern_index;

    // Test pattern generation

    always @(*) begin

        case (pattern_index)

            2'd0: write_data = 8'h00;
            2'd1: write_data = 8'hFF;
            2'd2: write_data = 8'hAA;
            2'd3: write_data = 8'h55;

            default: write_data = 8'h00;

        endcase

    end

    // Generate memory control signals

    always @(*) begin

        write_en = 0;
        read_en = 0;

        case (state)

            WRITE: write_en = 1;

            READ: read_en = 1;

            default: begin
                write_en = 0;
                read_en = 0;
            end

        endcase

    end

    // FSM sequential logic

    always @(posedge clk or posedge rst) begin

        if (rst) begin

            state <= IDLE;

            addr <= 0;
            pattern_index <= 0;

            busy <= 0;
            done <= 0;
            fail <= 0;

            test_count <= 0;

        end

        else begin

            case (state)

                IDLE: begin

                    if (start) begin

                        addr <= 0;
                        pattern_index <= 0;

                        busy <= 1;
                        done <= 0;
                        fail <= 0;

                        test_count <= 0;

                        state <= WRITE;

                    end

                end

                WRITE: begin

                    state <= READ;

                end

                READ: begin

                    state <= CHECK;

                end

                CHECK: begin

                    // Compare data and ECC flags

                    if ((read_data != write_data) ||
                        single_error ||
                        double_error) begin

                        fail <= 1;

                    end

                    test_count <= test_count + 1'b1;

                    // Check final address

                    if (addr == 4'd15) begin

                        // Check final pattern

                        if (pattern_index == 2'd3) begin

                            state <= DONE;

                            busy <= 0;
                            done <= 1;

                        end

                        else begin

                            addr <= 0;

                            pattern_index <=
                                pattern_index + 1'b1;

                            state <= WRITE;

                        end

                    end

                    else begin

                        addr <= addr + 1'b1;

                        state <= WRITE;

                    end

                end

                DONE: begin

                    if (!start) begin

                        state <= IDLE;

                    end

                end

                default: state <= IDLE;

            endcase

        end

    end

endmodule