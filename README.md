# rtl_template

A starting point for Verilog/SystemVerilog projects. Put your design in `rtl/`, your
testbenches in `tb/`, and use the same short commands to simulate, lint and synthesize
it, whichever tools you use:

```sh
make run       # simulate one test
make sim_all   # simulate every test
make lint      # check the code for mistakes
make synth     # turn it into gates
```

- **Simulate** with Icarus Verilog or Verilator
- **Synthesize** with Yosys, or build for a real FPGA with Quartus or Vivado
- **One settings file**, `project.yml`, to choose the tools
- **No tools installed?** Run everything in [Docker](#docker) instead

**Contents:** [Try it](#1-try-it) · [Start your own project](#2-start-your-own-project) ·
[What to delete](#3-what-to-delete) · [How to...](#how-to) · [Commands](#commands) ·
[Folders](#folders) · [FPGA builds](#fpga-builds) · [Docker](#docker) ·
[Problems](#common-problems) · [Contributing](#contributing)

## 1. Try it

You need Linux (on Windows, try WSL; only Linux is tested), `git`, `make`, and either
Docker or these tools:

```sh
# Ubuntu / Debian
sudo apt install make gawk git g++ zlib1g-dev iverilog verilator yosys gtkwave

# Arch
sudo pacman -S --needed base-devel git iverilog verilator yosys gtkwave
```

Get the template and run the example design:

```sh
git clone https://github.com/TharakaUJ/rtl_template.git
cd rtl_template
make doctor     # shows which tools were found
make sim_all    # should end with "2/2 passed"
make waves      # opens the signals in GTKWave or Surfer
```

`make help` lists every command.

## 2. Start your own project

This example makes a module called `blinky`. Use your own name instead.

**Step 1. Get a copy.** Clone the repository as above, or, if GitHub shows a
**Use this template** button on the repository page, use it to create your own.

**Step 2. Answer the setup questions.** Enter `blinky` for the project name and the
top-level module, then press Enter to accept the rest. Say yes to overwriting
`project.yml` and to creating the starter files.

```sh
make init
```

You now have `rtl/blinky.sv` (your design), `tb/tb_blinky.sv` (its testbench) and
`filelists/blinky.f` (the list of files the test needs).

**Step 3. Write the design** in `rtl/blinky.sv`:

```systemverilog
`timescale 1ns/1ps

module blinky (
    input  logic clk,
    input  logic rst_n,
    output logic led
);
    logic [3:0] count;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) count <= '0;
        else        count <= count + 1'b1;
    end

    assign led = count[3];
endmodule
```

**Step 4. Test it** in `tb/tb_blinky.sv`. Declare the new signal next to `clk`:

```systemverilog
    logic led;
```

and replace the `TODO` line with a check:

```systemverilog
        repeat (8) @(negedge clk);
        if (led !== 1'b1) errors++;
```

**Step 5. Run it:**

```sh
make run      # should print "TEST PASSED"
make waves    # look at the signals
make lint
make synth
```

**Step 6.** Delete the example files, as described next.

## 3. What to delete

Once your own module works, remove what you don't need:

| Delete | Why |
|---|---|
| `rtl/counter.sv`, `rtl/sync_fifo.sv` | example design; **also remove their lines from `filelists/design.f`** |
| `tb/tb_counter.sv`, `tb/tb_sync_fifo.sv` | example testbenches |
| `filelists/counter.f`, `filelists/sync_fifo.f` | example tests |
| `CONTRIBUTING.md`, `docs/roadmap.md` | about this template, not your project |
| `.github/workflows/docker.yml` | builds the template's Docker image; `DOCKER=1` works without it |
| `model/`, `reports/` | optional; delete them if you don't use them |
| `constraints/` | only needed for FPGA builds |

Also **replace** this `README.md` with your own. The template is MIT licensed, so keep its
`LICENSE` text with the `flow/` folder if you pick a different license for your design.

**Keep** `Makefile`, `project.yml`, `flow/`, `filelists/design.f` and `.gitignore`: the commands
need them. `build/` is generated, and `make clean` removes it.

## How to...

**Add a module.** Create `rtl/my_module.sv` and add `rtl/my_module.sv` to `filelists/design.f`,
below any packages it uses. Lint and synthesis read that list.

**Add a test.** For a test called `my_test`:

1. Write `tb/tb_my_test.sv` with a module called `tb_my_test`. Copy `tb/tb_counter.sv` or
   your starter testbench as a base.
2. Create `filelists/my_test.f` listing every file it needs, one per line:
   ```
   rtl/my_module.sv
   tb/tb_my_test.sv
   ```
3. Run `make run TEST=my_test`. `make sim_all` picks it up automatically.

A test passes when it prints `TEST PASSED`. On an error, call `$error` or `$fatal`.

**Look at waveforms.** Run the test first, then open it:

```sh
make run TEST=my_test
make waves TEST=my_test
```

This works if the testbench has the `$dumpfile` block from the starter file.

**Change a setting.** Edit `project.yml`, or run `make init` again. To change it for one
command only, put it on the command line:

```sh
make sim_all SIM_TOOL=verilator
```

The name is the section and key in capitals: `tool` under `sim` is `SIM_TOOL`.
`make config` shows all of them. `project.yml` supports only simple YAML: two levels,
plain values, `[a, b]` lists and `#` comments.

## Commands

| Command | What it does |
|---|---|
| `make help` | list all commands |
| `make init` | set up `project.yml` and starter files |
| `make doctor` | show which tools are installed |
| `make config` | show the current settings |
| `make run` | compile and run one test (`TEST=name` to choose) |
| `make sim_all` | run every test |
| `make waves` | open the waveform of a test |
| `make lint` | check the design with Verilator (and Verible, if installed) |
| `make synth` | synthesize the design |
| `make fpga` | build the FPGA bitstream (Quartus or Vivado); fails if timing is not met |
| `make program` | load the bitstream onto a board |
| `make gui` | open the design in Quartus or Vivado |
| `make reports` | copy size and timing results to `reports/` |
| `make clean` | delete `build/` |

## Folders

| Path | What goes in it |
|---|---|
| `project.yml` | project settings |
| `rtl/` | your design |
| `tb/` | testbenches, `tb_<name>.sv` |
| `filelists/` | `design.f` lists the whole design; every other `<name>.f` is a test |
| `constraints/` | FPGA clock and pin settings |
| `model/` | optional: reference models, test-data scripts |
| `reports/` | optional: results you want to keep in git |
| `docs/` | documentation |
| `flow/` | the scripts behind the commands; you don't need to touch it |
| `build/` | everything generated: logs, waveforms, bitstreams (not in git) |

Day to day you only need `rtl/`, `tb/` and `filelists/`.

## FPGA builds

Yosys does generic synthesis: a quick look at the size of your design, without a real
device. To build for a board, install Quartus (Intel) or Vivado (AMD/Xilinx), then:

1. Run `make init`, choose `quartus` or `vivado`, and enter your FPGA's part number.
2. Set your clock speed in `constraints/top.sdc` (Quartus) or `constraints/top.xdc`
   (Vivado). The examples use 50 MHz on a port called `clk`.
3. Add your board's pins in `constraints/top_pins.tcl` (Quartus) or
   `constraints/top_pins.xdc` (Vivado). **Do this before programming a real board:**
   without the file the tool picks pins itself, which is only good for a trial build.
4. Run `make fpga`, then `make program`. If the design misses the clock speed you set,
   `make fpga` fails and writes no bitstream: fix the design or lower the clock.

If Vivado isn't on your PATH, add `VIVADO=/path/to/vivado`. For Quartus, `CABLE=` selects
the programming cable. `make program` and `make gui` haven't been tested much yet;
reports are welcome.

## Docker

Add `DOCKER=1` to run a command in an image that already has Icarus, Verilator and Yosys:

```sh
make sim_all DOCKER=1
make waves DOCKER=1      # uses the waveform viewer on your computer
```

The first run downloads `ghcr.io/tharakauj/rtl-tools`. If that fails, build the image
yourself with `make docker_image`. Output goes to `build/docker/`. Quartus and Vivado are
not in the image.

## GitHub workflows

They run only when you start them, from the **Actions** tab with **Run workflow**:

- **CI** lints, simulates and synthesizes the design. To run it on every push and pull
  request, uncomment the triggers in `.github/workflows/ci.yml`.
- **Docker image** builds, tests and publishes the Docker image.

## Common problems

| Message | What to do |
|---|---|
| `A selected tool is missing` | install it, choose another in `project.yml`, or use `DOCKER=1` |
| `No filelists/<name>.f` | check the test name; the message lists the tests that exist |
| `did not print TEST PASSED` | the testbench ended without `$display("TEST PASSED")` |
| `No ... waves.fst. Run 'make run ...'` | run the test before `make waves` |
| `TODO: replace this line` | the starter testbench has no checks yet; write them there |
| `Timing constraints are not met` | the design is too slow for the clock in `constraints/`; the message names the report |
| Unknown module when simulating | add its file to `filelists/<name>.f` |
| Unknown module in lint or synthesis | add its file to `filelists/design.f` |
| `zlib.h` not found with Verilator | install `zlib1g-dev`, or set `waves: vcd` in `project.yml` |
| Cannot connect to the Docker daemon | start Docker: `sudo systemctl start docker` |

## Future ideas

None of these are scheduled, and help is welcome: diagrams of module hierarchy and state
machines, a `make new` module generator, automatic source discovery, Python (cocotb)
testbenches, code coverage, formal verification, VHDL, open-source FPGA builds, synthesis
history, and a VS Code extension. The full list is in [`docs/roadmap.md`](docs/roadmap.md).

## Contributing

Bug reports, documentation fixes, questions and new features are all welcome, including
first contributions. See [`CONTRIBUTING.md`](CONTRIBUTING.md).

## License

MIT, see [`LICENSE`](LICENSE).
