 SPI Master Controller RTL 

 📌 Overview

This project implements a **Serial Peripheral Interface (SPI) Master Controller** in Verilog, supporting **SPI Mode 0 (CPOL = 0, CPHA = 0)**. The design enables full-duplex communication between a master and slave device using MOSI, MISO, SCLK, and Chip Select signals.

 ⚙️ Features

* SPI Mode 0 implementation
* Full-duplex data transfer
* FSM-based design (IDLE → TRANSFER → DONE)
* Configurable clock divider for SPI clock generation
* Bit-wise data shifting using shift registers
* Self-checking testbench with loopback slave model
* Multiple test cases for verification

 🧠 Architecture

 FSM States

* **IDLE** – Waits for start signal
* **TRANSFER** – Performs serial data transmission and reception
* **DONE** – Completes transaction and outputs received data

 Key Components

* Clock Divider (for SCLK generation)
* TX Shift Register (MOSI)
* RX Shift Register (MISO)
* Edge Detection Logic

 🔄 Working Principle

* Data is transmitted on **MOSI** and received on **MISO**
* On **falling edge of SCLK** → Master sends data
* On **rising edge of SCLK** → Master samples data
* Communication is **bit-by-bit and simultaneous (full-duplex)**

 📂 Project Structure

spi-master-rtl/
│── rtl/
│   └── spi_master.v
│── tb/
│   └── spi_master_tb.v
│── waveforms/
│   └── simulation.vcd
│── README.md
```

 🧪 Simulation

 Tools Used

* Icarus Verilog
* GTKWave

 Run Simulation

```bash
iverilog -o spi_tb tb/spi_master_tb.v rtl/spi_master.v
vvp spi_tb
gtkwave simulation.vcd
```

 ✅ Test Cases Covered

* 0xA5 (alternating bits)
* 0xFF (all ones)
* 0x00 (all zeros)
* 0x55, 0xAA (pattern testing)

 📈 Results

* Successful transmission and reception of all test patterns
* Verified SPI timing behavior for Mode 0
* Correct synchronization between MOSI and MISO

 ⚠️ Limitations

* Supports only SPI Mode 0
* Single-byte transfer only
* No FIFO buffering
* No error handling

 🚀 Future Improvements

* Support for all SPI modes (0–3)
* Multi-byte data transfer
* FIFO integration
* APB/AXI interface
* Interrupt support
