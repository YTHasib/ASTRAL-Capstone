
`timescale 1ns/1ps

module tb_astral_top;

    // Clock and Reset
    logic clk = 0;
    logic rst = 0;

    // Incoming thermal data
    logic [7:0] pixel_in = 0;
    logic data_valid = 0;
    logic [7:0] task_id_in = 0;
    logic [1:0] priority_in = 0;

    // Processor control
    logic processor_ready = 0;

    // Status outputs
    logic input_ready;
    logic fifo_full;
    logic fifo_empty;
    logic fifo_read_valid;

    // Memory Controller outputs
    logic [7:0] processor_pixel;
    logic [7:0] processor_task_id;
    logic [1:0] processor_priority;
    logic processor_data_valid;

    // Generate 10 ns clock
    always #5 clk = ~clk;

    // Integrated system
    astral_top dut (
        .clk(clk),
        .rst(rst),
        .pixel_in(pixel_in),
        .data_valid(data_valid),
        .task_id_in(task_id_in),
        .priority_in(priority_in),
        .processor_ready(processor_ready),
        .input_ready(input_ready),
        .fifo_full(fifo_full),
        .fifo_empty(fifo_empty),
        .fifo_read_valid(fifo_read_valid),
        .processor_pixel(processor_pixel),
        .processor_task_id(processor_task_id),
        .processor_priority(processor_priority),
        .processor_data_valid(processor_data_valid)
    );

    initial begin

        // Test 1: Input Handler, FIFO, and Memory Controller Integration

        // Reset the system
        #2 rst = 1'b1;

        @(negedge clk);
        rst = 1'b0;

        // Step 1: Send a thermal pixel
        @(negedge clk);
        pixel_in = 8'd120;
        task_id_in = 8'd17;
        priority_in = 2'd2;
        data_valid = 1'b1;

        $display("\nTest 1: Tasks 1-3 Integration");

        // Step 2: Store data in FIFO
        @(posedge clk);
        #1;

        if (fifo_empty !== 1'b0)
            $fatal(1, "FAIL: FIFO Did Not Store Data");

        $display("PASS: Data Stored in FIFO");

        // Stop sending data
        @(negedge clk);
        data_valid = 1'b0;

        // Step 3: Memory Controller reads FIFO
        @(posedge clk);
        #1;

        if (fifo_read_valid !== 1'b1 ||
            fifo_empty !== 1'b1)
            $fatal(1, "FAIL: FIFO Read");

        $display("PASS: Memory Controller Read FIFO");

        // Step 4: Memory Controller receives the data
        @(posedge clk);
        #1;

        $display("Processor Data: Pixel = %0d, Task ID = %0d, Priority = %0d, Valid = %b",
                 processor_pixel, processor_task_id,
                 processor_priority, processor_data_valid);

        // Verify correct data transfer
        if (processor_pixel !== 8'd120 ||
            processor_task_id !== 8'd17 ||
            processor_priority !== 2'd2 ||
            processor_data_valid !== 1'b1)
            $fatal(1, "FAIL: Memory Controller Data Transfer");

        $display("PASS: Data Sent to Processor");

        // Step 5: Verify data is held while processor is not ready
        @(posedge clk);
        #1;

        if (processor_data_valid !== 1'b1)
            $fatal(1, "FAIL: Data Not Held");

        $display("PASS: Data Held Until Processor Ready");

        // Step 6: Allow processor to accept data
        @(negedge clk);
        processor_ready = 1'b1;

        @(posedge clk);
        #1;

        if (processor_data_valid !== 1'b0)
            $fatal(1, "FAIL: Processor Handshake");

        $display("PASS: Processor Handshake");

        $display("\nAll Tasks 1-3 Integration Checks Passed!");

        $finish;

    end

endmodule
