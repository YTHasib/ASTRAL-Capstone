
`timescale 1ns/1ps

module astral_top (
    input logic clk,
    input logic rst,

    // Incoming thermal data
    input logic [7:0] pixel_in,
    input logic data_valid,
    input logic [7:0] task_id_in,
    input logic [1:0] priority_in,

    // Temporary processor control
    input logic processor_ready,

    // Status outputs
    output logic input_ready,
    output logic fifo_full,
    output logic fifo_empty,
    output logic fifo_read_valid,

    // Memory Controller outputs
    output logic [7:0] processor_pixel,
    output logic [7:0] processor_task_id,
    output logic [1:0] processor_priority,
    output logic processor_data_valid
);

    // Task 1 to Task 2 signals
    logic [7:0] handler_pixel;
    logic [7:0] handler_task_id;
    logic [1:0] handler_priority;
    logic fifo_write;

    // Task 2 to Task 3 signals
    logic [7:0] fifo_pixel_out;
    logic [7:0] fifo_task_id_out;
    logic [1:0] fifo_priority_out;
    logic fifo_read_enable;


    // Task 1: Input Handler
    input_handler u_input (
        .clk(clk),
        .rst(rst),
        .data_in(pixel_in),
        .data_valid(data_valid),
        .task_id(task_id_in),
        .task_priority(priority_in),
        .fifo_full(fifo_full),
        .data_out(handler_pixel),
        .task_id_out(handler_task_id),
        .priority_out(handler_priority),
        .fifo_write(fifo_write),
        .data_ready(input_ready)
    );


    // Task 2: FIFO Buffer
    fifo_buffer u_fifo (
        .clk(clk),
        .rst(rst),
        .data_in(handler_pixel),
        .task_id_in(handler_task_id),
        .priority_in(handler_priority),
        .write_enable(fifo_write),
        .read_enable(fifo_read_enable),
        .data_out(fifo_pixel_out),
        .task_id_out(fifo_task_id_out),
        .priority_out(fifo_priority_out),
        .fifo_full(fifo_full),
        .fifo_empty(fifo_empty),
        .read_valid(fifo_read_valid)
    );


    // Task 3: Memory Controller
    memory_controller u_memory (
        .clk(clk),
        .rst(rst),

        // Inputs from FIFO
        .fifo_empty(fifo_empty),
        .fifo_read_valid(fifo_read_valid),
        .fifo_data_in(fifo_pixel_out),
        .fifo_task_id_in(fifo_task_id_out),
        .fifo_priority_in(fifo_priority_out),

        // Processor handshake
        .processor_ready(processor_ready),

        // FIFO read control
        .fifo_read_enable(fifo_read_enable),

        // Outputs to processor
        .processor_data_out(processor_pixel),
        .processor_task_id_out(processor_task_id),
        .processor_priority_out(processor_priority),
        .processor_data_valid(processor_data_valid)
    );

endmodule
