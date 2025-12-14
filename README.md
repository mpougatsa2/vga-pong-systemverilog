# VGA Pong Game – SystemVerilog

This project implements a 2-player Pong-style game using VGA output, written in SystemVerilog and targeting FPGA platforms.

## Features
- VGA signal generation (HSYNC / VSYNC)
- Frame-synchronous movement using VSYNC edge detection
- Paddle control via push buttons
- Ball movement with collision detection
- Score tracking for both players

## Files
- `top.sv` – Top-level VGA and game logic
- `edge_detector.sv` – VSYNC falling-edge detector
- `check_valid.sv` – Input validation logic
- `fpga_pins.xdc` – FPGA pin constraints

## Tools
- ModelSim (simulation)
- Vivado (synthesis & implementation)
