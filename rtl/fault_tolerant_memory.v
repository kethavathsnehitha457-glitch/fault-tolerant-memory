`timescale 1ns/1ps

module fault_tolerant_memory (

    input wire clk,
    input wire rst,

    // External memory interface

    input wire [3:0] addr,
    input wire [7:0] data_in,

    input wire write_en,
    input wire read_en,

    // Fault injection interface

    input wire fault_en,
    input wire [12:0] fault_mask,

    // BIST interface

    input wire bist_start,

    // Memory outputs

    output wire [7:0] data_out,

    output wire [3:0] syndrome,

    output wire single_error,
    output wire double_error,

    // BIST status outputs

    output wire bist_busy,
    output wire bist_done,
    output wire bist_fail,

    output wire [6:0] bist_test_count

);

    // Internal BIST signals

    wire [3:0] bist_addr;
    wire [7:0] bist_write_data;

    wire bist_write_en;
    wire bist_read_en;

    // Selected memory control signals

    wire [3:0] selected_addr;
    wire [7:0] selected_data;

    wire selected_write_en;
    wire selected_read_en;

    // Internal ECC signals

    wire [12:0] encoded_data;
    wire [12:0] memory_data;
    wire [12:0] corrupted_data;

    // ====================================
    // 1. Multiplexer for address
    // ====================================

    assign selected_addr = bist_busy ?
                           bist_addr :
                           addr;

    // ====================================
    // 2. Multiplexer for write data
    // ====================================

    assign selected_data = bist_busy ?
                           bist_write_data :
                           data_in;

    // ====================================
    // 3. Multiplexer for write enable
    // ====================================

    assign selected_write_en = rst ? 1'b0 :
                               bist_busy ?
                               bist_write_en :
                               write_en;

    // ====================================
    // 4. Multiplexer for read enable
    // ====================================

    assign selected_read_en = rst ? 1'b0 :
                              bist_busy ?
                              bist_read_en :
                              read_en;

    // ====================================
    // 5. ECC Encoder
    // ====================================

    ecc_encoder encoder (

        .data_in(selected_data),
        .code_out(encoded_data)

    );

    // ====================================
    // 6. Memory Array
    // ====================================

    memory_array memory (

        .clk(clk),

        .write_en(selected_write_en),
        .read_en(selected_read_en),

        .addr(selected_addr),

        .data_in(encoded_data),
        .data_out(memory_data)

    );

    // ====================================
    // 7. Fault Injector
    // ====================================

    fault_injector injector (

        .data_in(memory_data),

        .fault_mask(fault_mask),
        .fault_en(fault_en),

        .data_out(corrupted_data)

    );

    // ====================================
    // 8. ECC Decoder
    // ====================================

    ecc_decoder decoder (

        .code_in(corrupted_data),

        .data_out(data_out),

        .syndrome(syndrome),

        .single_error(single_error),
        .double_error(double_error)

    );

    // ====================================
    // 9. BIST Controller
    // ====================================

    bist_controller bist (

        .clk(clk),
        .rst(rst),

        .start(bist_start),

        .read_data(data_out),

        .single_error(single_error),
        .double_error(double_error),

        .addr(bist_addr),

        .write_data(bist_write_data),

        .write_en(bist_write_en),
        .read_en(bist_read_en),

        .busy(bist_busy),
        .done(bist_done),
        .fail(bist_fail),

        .test_count(bist_test_count)

    );

endmodule