`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.06.2026 12:19:42
// Design Name: 
// Module Name: tb_uart_fifo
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


module tb_uart_fifo;

    // ── Clock & baud - MUST match top module ──
    localparam CLK_FREQ    = 50_000_000;
    localparam BAUD_RATE   = 9600;
    localparam CLK_PERIOD  = 1_000_000_000 / CLK_FREQ; // 20 ns
    localparam BAUD_PERIOD = 1_000_000_000 / BAUD_RATE; // 104167 ns

    // ── DUT signals ──
    reg        clk, rst_n;
    reg        tb_uart_in;
    wire       tb_uart_out;
    wire       led_full, led_empty, led_rx_valid, led_rx_error;

    // ── Instantiate DUT ──
    uart_fifo dut (
        .clk          (clk),
        .rst_n        (rst_n),
        .uart_rxd     (tb_uart_in),
        .uart_txd     (tb_uart_out),
        .led_full     (led_full),
        .led_empty    (led_empty),
        .led_rx_valid (led_rx_valid),
        .led_rx_error (led_rx_error)
    );

    // ── Clock: 50 MHz = 20ns period ──
    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    // ── Task: send one UART byte (8N1) ──
    task send_byte;
        input [7:0] data;
        integer i;
        begin
            $display("[TB] Sending 0x%02X ('%s') @ %0t ns", data, data, $time);
            tb_uart_in = 0;             // START bit
            #(BAUD_PERIOD);
            for (i = 0; i < 8; i = i+1) begin
                tb_uart_in = data[i];   // Data LSB first
                #(BAUD_PERIOD);
            end
            tb_uart_in = 1;             // STOP bit
            #(BAUD_PERIOD);
        end
    endtask

    // ── Stimulus ──
    initial begin
        $dumpfile("uart_fifo.vcd");
        $dumpvars(0, tb_uart_fifo);

        // Init
        tb_uart_in = 1;  // idle HIGH
        rst_n      = 0;
        repeat(20) @(posedge clk);
        rst_n = 1;
        repeat(10) @(posedge clk);

        $display("\n========== UART FIFO Simulation Start ==========");

        // ── Test 1: Single byte 'A' ──
        $display("\n[TEST 1] Send single byte: A (0x41)");
        send_byte(8'h41);
        #(BAUD_PERIOD * 12);
        $display("[TEST 1] led_rx_valid=%b  led_rx_error=%b", led_rx_valid, led_rx_error);

        // ── Test 2: Word "HELLO" ──
        $display("\n[TEST 2] Send HELLO");
        send_byte(8'h48); // H
        send_byte(8'h45); // E
        send_byte(8'h4C); // L
        send_byte(8'h4C); // L
        send_byte(8'h4F); // O
        #(BAUD_PERIOD * 15);

        // ── Test 3: Fill FIFO ──
        $display("\n[TEST 3] Fill FIFO (16 bytes)");
        repeat(16) send_byte(8'hAA);
        $display("[TEST 3] FIFO full=%b (expected 1)", led_full);
        #(BAUD_PERIOD * 20);
        $display("[TEST 3] FIFO empty=%b after TX drain", led_empty);

        // ── Test 4: Framing error ──
        $display("\n[TEST 4] Framing error injection");
        tb_uart_in = 0; #(BAUD_PERIOD);       // START
        repeat(8) begin tb_uart_in = $random; #(BAUD_PERIOD); end
        tb_uart_in = 0; #(BAUD_PERIOD);       // BAD STOP (should be 1)
        tb_uart_in = 1; #(BAUD_PERIOD * 3);
        $display("[TEST 4] rx_error=%b (expected 1)", led_rx_error);

        $display("\n========== Simulation Complete ==========\n");
        #(BAUD_PERIOD * 5);
        $finish;
    end

    // ── Timeout watchdog ──
    initial begin
        #500_000_000; // 500ms sim time limit
        $display("[TIMEOUT] Simulation exceeded limit");
        $finish;
    end

    // ── Auto monitor ──
    initial begin
        $monitor("[MON] t=%0t  rx_valid=%b  full=%b  empty=%b  tx_out=%b",
                  $time, led_rx_valid, led_full, led_empty, tb_uart_out);
    end

endmodule
