# RTL Development Platform / template

## Overview
This is an open-source RTL development environment designed to simplify hardware project management, compilation, simulation, synthesis, debugging and analysis.

It starts as a reusable RTL project template and aims to evolve into a standalone project manager with GUI and IDE integration.

## Core Features

### 1. Project Templates
- Standard, reusable RTL project structure.
- Makefile-based build workflows.
- Central project configuration.
- Support for Verilog, SystemVerilog and eventually VHDL.
- Templates for FPGA, ASIC and simulation-only projects.

### 2. Toolchain Management
- Support multiple simulators and synthesis tools.
- Docker images with preconfigured toolchains.
- Selectable tool combinations and versions.
- Native tool installation support.
- Automated tool detection and configuration.

### 3. Build System
- Unified interface for compilation, simulation and synthesis.
- Automatic source discovery.
- Git integration and source-change detection.
- RTL dependency tracking.
- Incremental builds and content-based caching.
- Build history, logs and error reporting.

### 4. RTL Visualization
Automatically generate interactive visualizations from RTL:
- Module hierarchy and connectivity diagrams.
- FSM state-transition diagrams.
- Datapath visualization.
- Memory architecture and address maps.
- AXI and bus architecture diagrams.
- Clock-domain and reset visualization.
- Synthesized netlist visualization.

### 5. Simulation and Debugging
- Testbench management and regression testing.
- Waveform viewer integration.
- Signal inspection.
- AXI transaction visualization.
- Pipeline and FSM activity visualization.
- Python reference-model comparison.

### 6. Synthesis Analysis
- Resource utilization reports.
- Timing and critical-path analysis.
- Resource breakdown by module.
- Compare synthesis results across builds and Git commits.
- Track hardware metrics over time.

### 7. Documentation
- Automatically generate architecture diagrams.
- Module and interface documentation.
- Memory maps and register documentation.
- Build and synthesis reports.

### 8. GUI and IDE Integration
Eventually provide:
- Project explorer.
- Toolchain and build configuration.
- Build and simulation controls.
- Interactive RTL architecture explorer.
- Synthesis dashboard.
- VS Code extension or standalone desktop application.

## Architecture

Keep the core project manager independent of the user interface.

- Make: Build execution and workflow orchestration.
- Docker: Reproducible toolchain environments.
- Git: Version control and change tracking.
- GUI/VS Code: User interfaces.

## Long-Term Vision

Create a unified, reproducible and visual development environment for RTL and digital hardware engineering, rather than just another repository template.

Start with a reusable project template, then develop the build manager, dependency engine, RTL visualizers and GUI incrementally.- Make: Build execution and workflow orchestration.

## Template build-up (current work)

| Phase | Content | Status |
|---|---|---|
| 0 | Skeleton, `project.yml` + awk parser, `make init/help/config/doctor/clean` | done |
| 1 | Example RTL, self-checking testbenches, Icarus/Verilator simulation, `sim_all` regression, waves, `init` starter files | done |
| 2 | Lint (Verilator, optional Verible) | done |
| 3 | Synthesis: Yosys, Quartus, Vivado behind `make synth/fpga/program/gui/reports` | done |
| 4 | GitHub Actions CI | done |
| 5 | Docker toolchain image, `DOCKER=1 make <target>` | |

Afterwards: `make new` generator, auto-discovery, incremental builds, visualization,
cocotb/Python model comparison, VHDL, synthesis history, GUI / VS Code extension.
