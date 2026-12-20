# DigitalLogicToolkit

## Project Overview

Digital implementation of the Running Sum algorithm
using Verilog and VHDL.

## Mathematical Model

S(N) = N * (N - 1) / 2

- Input: 8-bit unsigned integer (0-255)
- Output: 15-bit unsigned integer
- Maximum result: 32385

## Architecture

The design uses a synchronous finite state machine:

- IDLE
- RUNNING
- FINISHED

The system includes a counter, accumulator,
input register and control logic.

## Control Signals

- clk: system clock
- reset: synchronous reset
- start: calculation request
- enable: calculation enable
- n: input value
- sum: accumulated result
- done: completion indicator

## Verification Results

| Implementation | Simulator | Passed | Failed |
|---|---|---:|---:|
| Verilog | Icarus Verilog 13.0 | 8 | 0 |
| VHDL | GHDL 5.1.1 | 8 | 0 |

Both simulations completed at 3360 ns
with a clock period of 10 ns.

## Verification Scenarios

- Zero input
- Standard input values
- Maximum input value
- Pause and resume
- Reset during calculation
- Restart after completion
- Input modification during calculation

## Project Structure

- src/verilog/ - Verilog implementation
- src/vhdl/ - VHDL implementation
- tests/ - Automated testbenches
- logs/ - Verification results
- results/ - VCD waveform files

## Simulation Environment

Verilog: local macOS environment.

VHDL: EDA Playground using GHDL and VHDL-2008.

## Project Status

Both HDL implementations completed.
All 16 functional test executions passed.
Waveform files generated and preserved.
