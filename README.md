# UART Receiver in Verilog

## Overview

This project implements a parameterized UART (Universal Asynchronous Receiver Transmitter) Receiver in Verilog HDL. The receiver uses a Finite State Machine (FSM) to receive serial data, convert it into parallel data, and detect communication errors such as parity and frame errors.

The design was simulated using **Verilator** and the waveforms were verified using **GTKWave**.

---

## Features

- Parameterized Clock Frequency and Baud Rate
- UART Receiver FSM
- Two-stage synchronizer for asynchronous input
- Receives 8-bit serial data (LSB First)
- Even parity checking
- Frame error detection
- Busy status indication
- Data ready flag
- Verilator compatible
- GTKWave waveform generation

---

## FSM States

- **IDLE** – Waits for the start bit
- **START** – Validates the start bit
- **RECV** – Receives 8 data bits
- **PARITY** – Checks even parity
- **STOP** – Verifies stop bit and updates output

---

## Project Structure

```
uart_receiver/
│
├── uart_receiver.v        # UART Receiver RTL
├── uart_receiver_tb.v     # Testbench
├── run.sh                 # Simulation script
├── uart_receiver_tb.vcd   # GTKWave waveform
└── README.md
```

---

## Design Specifications

| Parameter | Value |
|-----------|--------|
| Clock Frequency | 25 MHz |
| Baud Rate | 115200 bps |
| Data Bits | 8 |
| Parity | Even |
| Stop Bits | 1 |

---

## Test Cases

| Test Case | Description | Status |
|-----------|-------------|--------|
| Test 1 | Normal UART Frame | Passed |
| Test 2 | Normal UART Frame | Passed |
| Test 3 | Parity Error Injection | Error Detection Verified |
| Test 4 | Frame Error Injection | Error Detection Verified |

---

## Simulation

Simulation Tool:
- Verilator

Waveform Viewer:
- GTKWave

Compile and Run

```bash
chmod +x run.sh
./run.sh
```

---

## Outputs

The testbench displays:

- Received Data
- Simulation Time
- Busy Signal
- Data Ready Flag
- Parity Error
- Frame Error

Waveforms are generated in:

```
uart_receiver_tb.vcd
```

---

## Concepts Used

- Verilog HDL
- Finite State Machine (FSM)
- UART Protocol
- Two-stage Synchronizer
- Sequential Logic
- Parameterized Design
- RTL Simulation
- Functional Verification
- Verilator
- GTKWave

---

## Future Improvements

- Configurable Odd/Even/No Parity
- Configurable Stop Bits
- Oversampling Receiver (16x)
- FIFO Integration
- UART Transmitter
- SystemVerilog Verification Environment
- UVM Testbench

---

## Author

**Chandana Sri Sunkara**

B.Tech Electronics and Communication Engineering

VLSI Design & Verification Enthusiast

---

## License

This project is intended for educational and learning purposes.
