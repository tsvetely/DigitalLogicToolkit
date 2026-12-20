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

## CUPL Implementation

The Running Sum algorithm is also implemented in CUPL and
verified using Microchip WinCUPL II v1.1.0.

### Architecture

- 8-bit unsigned input N
- 15-bit unsigned accumulator
- 8-bit counter
- 8-bit input register
- Synchronous reset
- Clock enable with pause and resume support
- Restart after completion
- Dedicated PINNODE declarations for intermediate logic
- Virtual device target

The implementation calculates:

S(N) = N * (N - 1) / 2

The maximum supported result is S(255) = 32385.

### CUPL Verification

Compilation and functional simulation are performed automatically
using GitHub Actions on a Windows Server 2022 runner.

| Test scenario | Expected result | Status |
|---|---:|---|
| N = 0 | 0 | PASS |
| N = 5 | 10 | PASS |
| N = 10 | 45 | PASS |
| N = 255 | 32385 | PASS |
| Pause and resume | 45 | PASS |
| Reset during calculation | 0 | PASS |
| Restart after reset | 45 | PASS |
| Restart after completion | 45 | PASS |

- Functional test scenarios: 8
- Simulation vectors: 323
- Failed vectors: 0
- Compilation error code: 0

### Compilation and Simulation

The CUPL implementation is compiled using the virtual device
target and integrated simulation support:

    cupl.exe -als -kx -u cupl.dl virtual RunningSum.pld

Intermediate combinational signals are declared as dedicated
PINNODE nodes to prevent excessive Boolean expression expansion
during compilation.

### CUPL Project Files

| File | Description |
|---|---|
| src/cupl/RunningSum.pld | CUPL implementation |
| tests/cupl/RunningSum.si | Functional simulation vectors |
| results/cupl/RunningSum.abs | Compiled absolute model |
| results/cupl/RunningSum.sim | Simulation model |
| results/cupl/RunningSum.so | Simulation output |
| results/cupl/RunningSum.wo | Waveform output |
| logs/RunningSum.lst | Compiler listing |
| .github/workflows/wincupl.yml | Automated Windows verification |

## Overall Verification Results

| Language | Functional tests | Passed | Failed |
|---|---:|---:|---:|
| Verilog | 8 | 8 | 0 |
| VHDL | 8 | 8 | 0 |
| CUPL | 8 | 8 | 0 |
| **Total** | **24** | **24** | **0** |

All three implementations were verified through functional
simulation. Physical hardware programming and validation
are outside the scope of this project.

