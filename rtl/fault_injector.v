`timescale 1ns/1ps

module fault_injector (

    input wire [12:0] data_in,
    input wire [12:0] fault_mask,
    input wire fault_en,

    output wire [12:0] data_out

);

    assign data_out = fault_en ?
                      (data_in ^ fault_mask) :
                      data_in;

endmodule