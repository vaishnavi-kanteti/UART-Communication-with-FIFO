# UART Communication with FIFO Buffer

A Verilog HDL project that integrates a UART receiver, a synchronous FIFO buffer, and a UART transmitter. The design was developed and simulated in Xilinx Vivado.

> **Project scope:** RTL design and simulation only. This repository does not claim FPGA-board implementation or hardware testing.

## Overview

The receiver captures serial UART data and produces an 8-bit data word with a one-cycle valid indication. The FIFO buffers received words. When the transmitter is idle and the FIFO is non-empty, the top-level controller requests a FIFO read and starts serial transmission.

## Architecture

```text
UART RX
   |
   | 8-bit data + valid
   v
Synchronous FIFO (16 x 8)
   |
   | buffered data
   v
UART TX
   |
   v
Serial TX output
```

## Design configuration

| Parameter | Value in RTL |
|---|---:|
| Clock frequency | 50 MHz |
| Baud rate | 9600 |
| Data width | 8 bits |
| FIFO depth | 16 words |
| UART framing | 8 data bits, no parity, 1 stop bit (8N1) |

## Repository structure

```text
UART-Communication-with-FIFO/
├── README.md
├── .gitignore
├── rtl/
│   ├── uart_fifo.v
│   ├── uart_rx.v
│   ├── uart_tx.v
│   └── sync_fifo.v
├── testbench/
│   └── tb_uart_fifo.v
├── simulation/
│   └── existing_simulation.log
├── screenshots/
│   ├── vivado_screenshot_1.png
│   ├── vivado_screenshot_2.png
│   └── vivado_screenshot_3.png
└── vivado/
    └── project_35.xpr
```

## Tools

- Verilog HDL
- Xilinx Vivado / XSim (the supplied project was created with Vivado 2025.2)

## Running the simulation

1. Open `vivado/project_35.xpr` in Vivado.
2. If Vivado reports missing source paths, add the RTL files from `rtl/` and the testbench from `testbench/` to the appropriate Design and Simulation Sources sets.
3. Set `uart_fifo` as the design top and `tb_uart_fifo` as the simulation top.
4. Run **Run Simulation → Run Behavioral Simulation**.

The `.xpr` file is included as the original project descriptor. Because the original project was moved and its generated folders were excluded, Vivado may require source-path relinking when opened on another computer.

## Existing simulation status

The supplied XSim log is included in `simulation/existing_simulation.log` as a record of the run. It shows serial activity and testbench checks, but it does **not** establish that every test passed:

- The FIFO-full check printed `full=0` although the test expected `1`.
- The framing-error check printed `rx_error=0` although the test expected `1`.

These checks need investigation and a fresh simulation before the design can be described as fully verified. The testbench's current FIFO-fill sequence allows the transmitter to drain data while bytes are being received, which may prevent the FIFO from reaching its full condition.

## Limitations

- Simulation-only project; no FPGA board implementation or physical testing is claimed.
- No timing-closure or resource-utilization results are claimed.
- The included simulation log is from the supplied project archive and is not represented as a newly rerun simulation.

## Future improvements

- Correct and verify the FIFO-full test so it deliberately prevents reads while filling the FIFO.
- Investigate the framing-error stimulus and check the error indication at the correct sampling time.
- Add self-checking assertions for received and retransmitted bytes.
- Re-run behavioral simulation and document passing test cases.
- Add fresh waveform screenshots after the testbench is corrected.

## Author

Vaishnavi Kanteti
