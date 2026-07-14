`timescale 1ns/1ps
module uart_receiver #(
 parameter integer CLOCK_FREQ = 25000000, parameter BAUD_RATE = 115200
)
(
 input wire clk,
 input wire rst_n,
 input wire serial_in,
 output reg [7:0] data_out,
 output reg data_ready,
 output reg frame_error,
 output reg parity_error,
 output wire busy
);
localparam integer CLKS_PER_BIT = CLOCK_FREQ / BAUD_RATE ;
 localparam IDLE = 3'd0;
 localparam START = 3'd1;
 localparam RECV = 3'd2;
 localparam PARITY = 3'd3;
 localparam STOP = 3'd4;

 reg [2:0] state;
 reg [31:0] clk_count;
 reg [2:0] bit_index;
 reg [7:0] data_buf;
 reg rx_meta;
 reg rx_sync;

assign busy = (state != IDLE);

 // Synchronizer for asynchronous UART input
 always @(posedge clk) begin //1:receiver array registers 
 rx_meta <= serial_in;       //2stage Synchronizer to reduce the metastability when sampling the asynchronous uart input
 rx_sync <= rx_meta;
 end

 // UART Receiver FSM 
 always @(posedge clk) begin //2:
 if (!rst_n) begin
 state <= IDLE;
 clk_count <= 32'd0;
 bit_index <= 3'd0;
 data_buf <= 8'd0;
 data_out <= 8'd0;
 data_ready <= 1'b0;
 frame_error <= 1'b0;
 parity_error <= 1'b0;
 end

else begin
 //clear flags
 data_ready <= 1'b0;
 frame_error <= 1'b0;
 parity_error <= 1'b0;

 case (state) 
 IDLE: begin
 clk_count <= 32'd0;
 bit_index <= 3'd0;
 if (rx_sync == 1'b0)
 state <= START;
 end

 START: begin
 if (clk_count == (CLKS_PER_BIT >> 1)) begin  //start state  waits half a bit period and validates that it is genuine to start bit and not caused by noise or glitches
 clk_count <= 32'd0;
 if (rx_sync == 1'b0)
 state <= RECV;
 else
 state <= IDLE;
 end
 else begin
 clk_count <= clk_count + 1'b1;
 end
 end

 RECV: begin
 if (clk_count == CLKS_PER_BIT-1) begin
 clk_count <= 32'd0;
 // UART sends LSB first
 data_buf[bit_index] <= rx_sync;
 if (bit_index == 3'd7) begin
 bit_index <= 3'd0;
 state <= PARITY;
 end
 else begin
 bit_index <= bit_index + 1'b1;
 end
 end
 else begin
 clk_count <= clk_count + 1'b1;
 end
 end

 PARITY : begin
 if(clk_count == CLKS_PER_BIT-1) begin
 clk_count <= 32'd0;
 if(rx_sync != (^data_buf)) begin
 parity_error <= 1'b1;
 state <= IDLE;
 end 
 else begin
 state <= STOP;
 end
 end
 else
 clk_count <= clk_count + 1 ;
 end

 STOP: begin
 if (clk_count == CLKS_PER_BIT-1) begin
 clk_count <= 32'd0;
 if(rx_sync) begin
 data_out <= data_buf;
 data_ready <= 1'b1;
 end
 else begin
 frame_error <= 1'b1;
 end
 state <= IDLE ;
 end
 else 
 clk_count <= clk_count+1;
 end

default: begin
state <= IDLE ;
end

 endcase
 end

 end
endmodule
