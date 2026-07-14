`timescale 1ns/1ps

module uart_receiver_tb;

localparam CLK_PERIOD = 40;
localparam CLOCK_FREQ = 25000000;
localparam BAUD_RATE  = 115200;
localparam CLKS_PER_BIT = CLOCK_FREQ / BAUD_RATE;
localparam BIT_TIME = CLK_PERIOD * CLKS_PER_BIT;

reg clk;
reg rst_n;
reg serial_in;

wire [7:0] data_out;
wire data_ready;
wire frame_error;
wire parity_error;
wire busy;
integer test_fail;
integer rx_count;

// DUT
uart_receiver #(.CLOCK_FREQ(CLOCK_FREQ),.BAUD_RATE(BAUD_RATE)) dut (
    .clk(clk),
    .rst_n(rst_n),
    .serial_in(serial_in),
    .data_out(data_out),
    .data_ready(data_ready),
    .frame_error(frame_error),
    .parity_error(parity_error),
    .busy(busy));

// Clock generation
always #(CLK_PERIOD/2) clk <= ~clk;

// UART Transmitter Task
task send_uart_frame;
input [7:0] payload;
input parity_error_inject;
input frame_error_inject;

reg parity_bit;
integer i;

begin

    // Even parity
    parity_bit = ^payload;

    if(parity_error_inject)
        parity_bit = ~parity_bit;

    // Idle
    serial_in = 1'b1;
    #(BIT_TIME);

    // Start bit
    serial_in = 1'b0;
    #(BIT_TIME);

    // Data bits (LSB first)
    for(i=0;i<8;i=i+1)
    begin
        serial_in = payload[i];
        #(BIT_TIME);
    end

    // Parity
    serial_in = parity_bit;
    #(BIT_TIME);

    // Stop bit
    if(frame_error_inject)
        serial_in = 1'b0;
    else
        serial_in = 1'b1;

    #(BIT_TIME);

    // Return to idle
    serial_in = 1'b1;
    #(BIT_TIME);
end
endtask

// Monitor
always @(posedge clk)
begin

    if(data_ready)
    begin
        rx_count <= rx_count + 1;

        $display("--------------------------------------");
        $display("RX[%0d]",rx_count);
        $display("Time          = %0t",$time);
        $display("Data          = %h",data_out);
        $display("Busy          = %b",busy);
        $display("Frame Error   = %b",frame_error);
        $display("Parity Error  = %b",parity_error);
        $display("--------------------------------------");
    end
end

// Test Sequence
initial
begin
    clk       = 1'b0;
    rst_n     = 1'b0;
    serial_in = 1'b1;
    rx_count  = 0;

    // Hold reset
    #(10*CLK_PERIOD);
    rst_n = 1'b1;

    #(5*CLK_PERIOD);

    // Test 1 : Normal Frame
    $display("\n===== TEST-1 : NORMAL FRAME =====");
    send_uart_frame(8'h3C,0,0);

    #(3*BIT_TIME);

    // Test 2 : Normal Frame
    $display("\n===== TEST-2 : NORMAL FRAME =====");
    send_uart_frame(8'hA5,0,0);

    #(3*BIT_TIME);
    // Test 3 : Parity Error
    $display("\n===== TEST-3 : PARITY ERROR =====");
    send_uart_frame(8'h55,1,0);

    test_fail = 0;

    if(parity_error)
        $display("PASS : Parity Error Detected");
    else
    begin
        $display("FAIL : Parity Error NOT Detected");
         test_fail = test_fail + 1 ;
    end

    #(3*BIT_TIME);

    // Test 4 : Frame Error
    $display("\n===== TEST-4 : FRAME ERROR =====");
    send_uart_frame(8'hAA,0,1);

    if(frame_error)
        $display("PASS : Frame Error Detected");
    else
    begin
        $display("FAIL : Frame Error NOT Detected");
         test_fail = test_fail + 1 ;
    end

    // Summary
    #(5*BIT_TIME);

    $display("\n=================================");
    $display("UART Receiver Verification Done");
    $display("Total Valid Bytes Received = %0d",rx_count);
    $display("=================================\n");

    if(test_fail==0)
        $display("PASS : UART Receiver Test Passed");
    else
        $display("FAIL : UART Receiver Test Failed");

    #(10*CLK_PERIOD);

    $finish;

end

// Generate GTKWave Dump
initial
begin
    $dumpfile("uart_receiver_tb.vcd");
    $dumpvars(0,uart_receiver_tb);
end

endmodule
