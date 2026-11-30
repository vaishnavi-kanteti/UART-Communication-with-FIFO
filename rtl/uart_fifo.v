`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.06.2026 12:17:41
// Design Name: 
// Module Name: uart_fifo
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module uart_fifo (
    input  wire clk,
    input  wire rst_n,
    input  wire uart_rxd,
    output wire uart_txd,
    output wire led_full,
    output wire led_empty,
    output wire led_rx_valid,
    output wire led_rx_error
);
    // Parameters - matched across ALL modules
    localparam CLK_FREQ  = 50_000_000;
    localparam BAUD_RATE = 9600;

    wire [7:0] rx_data;
    wire       rx_valid, rx_error;
    wire [7:0] fifo_dout;
    wire       fifo_full, fifo_empty;
    wire       fifo_rd_en;
    wire       tx_busy;

    // UART RX
    uart_rx #(.CLK_FREQ(CLK_FREQ), .BAUD_RATE(BAUD_RATE)) u_rx (
        .clk      (clk),
        .rst_n    (rst_n),
        .rx_in    (uart_rxd),
        .rx_data  (rx_data),
        .rx_valid (rx_valid),
        .rx_error (rx_error)
    );

    // FIFO
    sync_fifo #(.DATA_WIDTH(8), .DEPTH(16), .ADDR_BITS(4)) u_fifo (
        .clk        (clk),
        .rst_n      (rst_n),
        .wr_en      (rx_valid && !fifo_full),
        .wr_data    (rx_data),
        .full       (fifo_full),
        .rd_en      (fifo_rd_en),
        .rd_data    (fifo_dout),
        .empty      (fifo_empty),
        .fill_level ()
    );

    // Read FIFO only when TX is free and FIFO has data
    assign fifo_rd_en = !tx_busy && !fifo_empty;

    // UART TX
    uart_tx #(.CLK_FREQ(CLK_FREQ), .BAUD_RATE(BAUD_RATE)) u_tx (
        .clk      (clk),
        .rst_n    (rst_n),
        .tx_data  (fifo_dout),
        .tx_start (fifo_rd_en),
        .tx_busy  (tx_busy),
        .tx_out   (uart_txd)
    );

    assign led_full     = fifo_full;
    assign led_empty    = fifo_empty;
    assign led_rx_valid = rx_valid;
    assign led_rx_error = rx_error;
endmodule
