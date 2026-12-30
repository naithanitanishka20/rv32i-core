# RV32I RISC-V Core

SystemVerilog implementation of a 32-bit RV32I processor, built in stages:
single-cycle first, then a 5-stage pipeline.

## Status
- [X] ALU + testbench
- [X] Register file + testbench
- [X] Immediate generator
- [X] Control unit
- [X] Single-cycle core
- [X] Verified with programs
- [X] Timing report
Baseline (Artix-7, Vivado 2018.2): ~50% LUT, timing closed at 55 MHz (18 ns clock), critical path ≈17.8 ns.
## Folders
- rtl/  design files
- tb/   testbenches
- prog/ test programs
- sim/  simulation scripts and waveforms
- docs/ notes, diagrams, project log
