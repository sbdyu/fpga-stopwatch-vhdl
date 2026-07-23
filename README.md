# Modular FPGA Stopwatch in VHDL

## Overview

This project implements a modular stopwatch for an FPGA using VHDL. The design is divided into separate modules for button synchronization and debouncing, stopwatch timing, seven-segment display scanning, and digit decoding.

The stopwatch is controlled by one active-low push button:

- The first valid press clears the current time and starts the stopwatch.
- The second valid press stops the stopwatch and stores the measured result.
- A new start preserves the previously saved result until the next stop event.

The design assumes a **50 MHz system clock** by default.

## Project Structure

```text
.
├── README.md
├── LICENSE
├── display.vhd
├── button_debounce.vhd
├── stopwatch_core.vhd
├── display_scanner.vhd
└── seven_seg_decoder.vhd
```

## Module Description

### `display.vhd`

Top-level structural module. It connects all submodules and exposes the external FPGA ports.

| Port | Direction | Description |
|---|---|---|
| `clk` | Input | System clock |
| `bt` | Input | Active-low push button |
| `seg(7 downto 0)` | Output | Seven-segment and decimal-point signals |
| `dig(7 downto 0)` | Output | Active-low digit-enable signals |
| `led(3 downto 0)` | Output | Saved minute value |

The top-level module does not use explicit `generic map` statements. Each submodule uses the default generic values declared in its own entity.

### `button_debounce.vhd`

Synchronizes the asynchronous push-button input and applies digital debouncing.

Default settings:

- System clock: 50 MHz
- Debounce interval: 10 ms
- Active button level: low

Each valid press produces a one-clock-cycle pulse.

### `stopwatch_core.vhd`

Implements the stopwatch timing and result-storage logic.

Timing ranges:

- Milliseconds: 0 to 999
- Seconds: 0 to 59
- Minutes: 0 to 15

After 15 minutes, 59 seconds, and 999 milliseconds, the timer wraps back to zero.

### `display_scanner.vhd`

Controls the multiplexing of the eight-digit seven-segment display.

- Digits 0 to 3 show the current stopwatch value.
- Digits 4 to 7 show the saved stopwatch value.
- Digit-enable outputs are active-low.
- The default scan-step frequency is 1 kHz.

### `seven_seg_decoder.vhd`

Converts decimal values from 0 to 9 into active-low common-anode seven-segment patterns and controls the decimal point.

## Design Hierarchy

```text
display
├── button_debounce
├── stopwatch_core
├── display_scanner
└── seven_seg_decoder
```

Set `display` as the top-level module in the FPGA development tool.

## Adding the Design to Xilinx ISE

1. Create or open an ISE project.
2. Add all five `.vhd` files to the same project.
3. Set `display` as the **Top Module**.
4. Add a board-specific UCF constraint file.
5. Run synthesis, implementation, and bitstream generation.

## Clock Configuration

The default generic value used by the timing-related modules is:

```vhdl
generic (
    CLK_FREQ_HZ : positive := 50_000_000
);
```

No explicit `generic map` is used in `display.vhd`, so the default values are applied automatically.

When using a board with a clock other than 50 MHz, either:

1. Change the default `CLK_FREQ_HZ` value in the relevant submodule files, or
2. Add explicit `generic map` statements in `display.vhd`.

The value of `CLK_FREQ_HZ` must match the actual clock connected to the top-level `clk` port. It does not generate or change the clock signal; it is only used to calculate timing intervals.

## Constraint File

A UCF or XDC file is not included because physical pin assignments depend on the FPGA board.

Create a board-specific constraint file for these top-level ports:

```text
clk
bt
seg(7 downto 0)
dig(7 downto 0)
led(3 downto 0)
```

Only ports declared in the top-level `display` entity can be assigned directly to physical FPGA I/O pins.

## Hardware Notes

- The push button is active-low by default.
- The seven-segment outputs are active-low.
- The digit-enable outputs are active-low.
- The decoder is intended for a common-anode seven-segment display.
- The four LEDs display the saved minute value.
- No board-specific constraint file or FPGA tool project file is included.

## License

This project is licensed under the MIT License. See the `LICENSE` file for details.

