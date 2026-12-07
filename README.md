# Sequential Logic Circuits & Synchronous Counters (DE10-Lite FPGA)

This repository contains the hierarchical Verilog HDL modules, Quartus Prime project files, and hardware verification details for **Lab 3**, covering fundamental sequential logic elements, switch debouncing, and 4-bit synchronous counters on the Terasic **DE10-Lite** FPGA board.

## Project Overview

The project is organized into two main parts:

### Part 1: Clock Conditioning & Sequential Logic Submodules
- **Debounced Clock (`DCLK`):** Pairs an RS-NAND latch with a clock divider (`CDIV`) driven by the onboard 50 MHz clock (20 ns period) and a delay reset bit (`CDIV28`) so pressing `KEY[0]` generates a clean single pulse without mechanical switch bounce.
- **Memory & Flip-Flop Submodules:**
  - **RS-NAND & RS-NOR Flip-Flops:** Tested across input states on `KEY[1:0]` (with inversion for RS-NOR), observing set/reset behavior and invalid/simultaneous assertion states on `LEDR[3:0]`.
  - **Level-Triggered D Latch (`DL`):** Enabled via `KEY[1]` with input `SW[4]` and output `LEDR[4]`.
  - **Edge-Triggered D Flip-Flops (`DF`):** Instantiated for both rising edge (`DCLK`, `SW[5]` $\rightarrow$ `LEDR[5]`) and falling edge (`~DCLK`, `SW[6]` $\rightarrow$ `LEDR[6]`).
  - **T Flip-Flop (`TF`):** Driven by `DCLK` and `SW[7]`, verified for toggle and hold operation on `LEDR[7]`.
  - **JK Flip-Flop (`JKFF`):** Driven by `DCLK` and `SW[9:8]`, verified across all four operating modes on `LEDR[8]`.

### Part 2: 4-Bit Synchronous Counters
- **4-Bit Binary Counter (`BC`):** Built from four `TF` submodules (`BC0`–`BC3`) sharing `DCLK` and reset, with toggle enables wired as `1`, `BC[0]`, `&BC[1:0]`, and `&BC[2:0]`. Cycles through all 16 hexadecimal states (`0`–`F`), displayed on `HEX0` (via `Seg7`) alongside binary values on `HEX5`–`HEX2`.
- **4-Bit Polynomial Counter (`PC`):** Built from four `DF` submodules (`PC0`–`PC3`) configured as a shift register with XNOR feedback (`~PC[2] ^ PC[3]`) into `PC0` so it cycles through 15 states without locking in `0000`, displayed on `HEX1` (via `Seg7`).

## Tools & Hardware
- **HDL:** Verilog
- **Toolchain:** Intel/Altera Quartus Prime Lite Edition & Terasic System Builder (`BEE271Lab3`)
- **Target Board:** Terasic DE10-Lite (MAX 10 FPGA)

## Verification
- **Hardware Testing:** Programmed onto the DE10-Lite and verified truth tables, edge-triggering behavior, and counter state transitions across clock pulses using switches (`SW`), pushbuttons (`KEY`), LEDs (`LEDR`), and seven-segment displays (`HEX`).
