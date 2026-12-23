# rtl_template

A reusable RTL project template: one `project.yml` for settings, Make for every workflow,
plain file lists for sources. It is the first step towards an RTL development platform;
see [`docs/roadmap.md`](docs/roadmap.md).

## Quick start

```sh
make init      # set up project.yml: name, top module, tools, FPGA device
make help      # list targets
make doctor    # which tools are installed; fails if a tool selected in project.yml is missing
make config    # settings from project.yml, after command-line overrides

make run                         # default test from project.yml
make run TEST=sync_fifo          # one test: tests/sync_fifo.f, top tb_sync_fifo
make sim_all                     # every test; fails if any test fails
make sim_all SIM_TOOL=verilator  # same with Verilator
make waves TEST=sync_fifo        # open the waveform in Surfer or GTKWave
make lint                        # Verilator -Wall on rtl/design.f (+ Verible if installed)
```

The example design (`rtl/counter.sv`, `rtl/sync_fifo.sv`) is there to show the
conventions and to check that the flow works. `make init` offers starter files for
your top module and first test; once you have those, delete the `counter` and
`sync_fifo` files in `rtl/`, `tb/` and `tests/`, and their lines in `rtl/design.f`.

## Tests

A test `<name>` is a file list `tests/<name>.f` (paths from the project root) whose
testbench has top module `tb_<name>`. It passes when the simulator exits with 0 and
prints `TEST PASSED`; call `$fatal` on failure. For waves, the testbench dumps to the
file given by `+dumpfile=` (see `tb/tb_counter.sv`); `sim.waves` in `project.yml`
picks `fst`, `vcd` or `none`. Output goes to `build/sim/<tool>/<test>/`.

## Layout

| Path | What |
|---|---|
| `project.yml` | project settings: top module, simulator, synthesis tool, FPGA device |
| `rtl/` | design sources and `design.f` |
| `tb/` | self-checking testbenches `tb_<name>.sv` |
| `tests/` | one file list `<name>.f` per test |
| `constraints/` | `.sdc` / `.xdc` / pin files |
| `model/` | optional reference models and vector generators |
| `reports/` | committed result summaries |
| `docs/` | roadmap and documentation |
| `flow/` | the template's build infrastructure; replace it to upgrade, don't edit per project |
| `build/` | all generated output (ignored by git) |

## Synthesis

`synth.tool` in `project.yml` picks the flow. The design is `rtl/design.f` with top
module `project.top`, and every flow has the same targets:

| Target | yosys | quartus | vivado |
|---|---|---|---|
| `make synth` | generic synthesis, cell stats | analysis & synthesis | `synth_design` |
| `make fpga` | – | fit, `.sof`, timing | place, route, `.bit`, timing |
| `make program` | – | JTAG via `CABLE` | first JTAG device |
| `make gui` | – | Quartus project | latest checkpoint |
| `make reports` | stats to `reports/yosys/` | summaries to `reports/quartus/` | utilization, timing to `reports/vivado/` |

Only the steps whose inputs changed are rerun: sources, file list, constraints or
FPGA settings. Constraints are `fpga.sdc` (timing; `.sdc` for Quartus, `.xdc` for
Vivado) and `fpga.pins`; without a pin file the tool places the pins itself.
If `vivado` is not on your PATH, pass `VIVADO=/path/to/vivado`.

```sh
make synth                                   # yosys, from project.yml
make fpga SYNTH_TOOL=quartus                 # full Quartus build
```

## Docker

Add `DOCKER=1` to run a target in an image that has Icarus, Verilator and Yosys,
so you don't need to install them:

```sh
make sim_all DOCKER=1
make waves DOCKER=1      # opens the container's waveform in your local viewer
make docker_image        # build the image locally instead of pulling it
```

Output goes to `build/docker/`. Quartus and Vivado are not in the image; run them
natively. The image is `ghcr.io/tharakauj/rtl-tools`; set `DOCKER_IMAGE` to use another.

## GitHub workflows

Both run only by hand (Actions tab, "Run workflow"): **CI** lints, simulates and
synthesizes the design; **Docker image** builds, tests and pushes the image to ghcr.io.
To run CI on pushes and pull requests, uncomment the triggers in `.github/workflows/ci.yml`.

## Configuration

`project.yml` uses a small YAML subset: at most two levels, scalars or inline lists
`[a, b]`, and `#` comments. Each key becomes a Make variable (`sim.tool` → `SIM_TOOL`),
and a value on the command line overrides it:

```sh
make config SIM_TOOL=verilator
```

Only `make` and a POSIX `awk` are needed for the flow itself.

## License

MIT, see [`LICENSE`](LICENSE).
