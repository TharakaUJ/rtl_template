# Roadmap

`rtl_template` is a reusable RTL project template today. The long-term idea is a unified,
reproducible and visual development environment for RTL design, built up in small steps on
top of it.

## Done

- Project structure, `project.yml` settings, `make init/help/config/doctor/clean`
- Simulation with Icarus Verilog and Verilator, regression (`make sim_all`), waveforms
- Lint with Verilator, and optionally Verible
- Synthesis with Yosys, Quartus and Vivado, rerunning only what changed
- GitHub Actions CI (started by hand for now)
- Docker image with the open-source tools (`DOCKER=1`)

## Future ideas

**Nothing below is planned or scheduled.** It is a list of things that would be good to
have. To work on one, open an issue first; see [`CONTRIBUTING.md`](../CONTRIBUTING.md).

### Good first contributions
- `make new`: create a module, its testbench and its test list
- `make format` with Verible
- Run tests in parallel in `make sim_all`
- Example pin files for popular FPGA boards
- Testing and fixes for macOS and WSL

### Project templates
- VHDL support
- Separate templates for FPGA, ASIC and simulation-only projects
- More example designs, such as a UART or an AXI-Lite register block

### Toolchains
- Selectable tool versions, and Docker images for each
- Help with installing tools natively
- Open-source FPGA builds with nextpnr (iCE40, ECP5)
- ASIC flow with OpenROAD and an open PDK such as SKY130
- More simulators, such as Questa, VCS and Xcelium

### Build system
- Automatic source discovery and RTL dependency tracking
- Incremental simulation builds and content-based caching
- Git-aware builds: rerun only the tests affected by a change
- Build history and clearer error summaries

### Simulation and verification
- Python testbenches with cocotb, and comparison with Python reference models
- Code and functional coverage reports
- Formal verification with SymbiYosys
- Random seeds and per-test options in regressions
- Views of AXI transactions, pipelines and state machines

### Visualization
- Module hierarchy and connectivity diagrams
- State-machine and datapath diagrams
- Memory maps, AXI and bus diagrams
- Clock-domain and reset diagrams, and clock-domain-crossing checks
- Synthesized netlist viewer

### Synthesis analysis
- Resource use by module, and critical paths
- Compare results between builds and Git commits
- Track size and timing over time, and warn when they get worse

### Documentation
- Generate module, interface and register documentation from the RTL
- Generate architecture diagrams and build reports

### GUI and editor integration
- VS Code extension or desktop application
- Project explorer, tool settings, build and simulation controls
- Interactive architecture explorer and synthesis dashboard

## Design principles

The core stays independent of any user interface: Make runs the builds, Docker provides
reproducible tools, Git tracks changes, and a GUI or editor extension would sit on top.
