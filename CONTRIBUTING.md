# Contributing

Thanks for helping! You don't need to be an RTL expert: fixing a confusing sentence in the
README is as useful as adding a feature.

## Ways to help

- **Report a bug or ask a question:** open an
  [issue](https://github.com/TharakaUJ/rtl_template/issues). For a bug, include the command
  you ran, its output, and the output of `make doctor` and `make config`.
- **Test on your setup:** other Linux distributions, WSL, macOS, and real FPGA boards.
  `make program` and `make gui` especially need testing.
- **Improve the docs:** if something confused you, it will confuse others.
- **Build a feature:** pick one from [`docs/roadmap.md`](docs/roadmap.md) or suggest your
  own. For anything larger than a small fix, open an issue first so we can agree on the
  approach before you spend time on it.

## Making a change

1. Fork the repository on GitHub and clone your fork.
2. Create a branch: `git switch -c my-change`
3. Make the change.
4. Run the checks:
   ```sh
   make lint
   make sim_all SIM_TOOL=iverilog
   make sim_all SIM_TOOL=verilator
   make synth SYNTH_TOOL=yosys
   ```
   Without the tools installed, add `DOCKER=1` to each one. If you changed the Quartus or
   Vivado flow, run `make fpga` with that tool too, if you have it.
5. Commit, push the branch to your fork, and open a pull request against `main`.

In the pull request, say what changed, why, and what you tested. If you couldn't test
something, just say so. CI doesn't start by itself at the moment, so a maintainer will run
it. Pull requests are squashed into one commit, so don't worry about a tidy history.

## Guidelines

- **Keep it simple.** Prefer the smallest change that works, and avoid options nobody has
  asked for yet.
- **One topic per pull request.**
- **No new dependencies for the core flow.** It needs only `make`, `bash` and standard
  command-line tools such as `awk` and `sed`. Shell scripts are POSIX `sh`, and awk
  scripts are POSIX `awk`. Python is fine for optional extras, not for the core.
- **Generated files go in `build/`.**
- **Update the docs** when a command or setting changes. The text after `##` on a Make
  target is what `make help` shows.
- **Style:** 4 spaces, tabs in Makefiles, 2 spaces in YAML (see `.editorconfig`).
- **RTL:** SystemVerilog, one module per file, file named after the module, active-low
  reset `rst_n`, and a testbench that checks its own results.

## Where things are

| Path | What |
|---|---|
| `Makefile` | entry point, includes the files below |
| `flow/make/common.mk` | configuration, `help`, `init`, `doctor`, `clean` |
| `flow/make/sim.mk`, `lint.mk` | simulation and lint |
| `flow/make/synth.mk` | loads `yosys.mk`, `quartus.mk` or `vivado.mk` |
| `flow/make/docker.mk`, `flow/docker/` | `DOCKER=1` and its image |
| `flow/config/yaml2mk.awk` | turns `project.yml` into Make variables |
| `flow/scripts/` | `init` and `doctor` |
| `flow/templates/` | starter files that `make init` copies |

**Adding a synthesis tool:** create `flow/make/<tool>.mk` with the targets `synth`, `fpga`,
`program`, `gui` and `reports`; `yosys.mk` is the shortest example. Then add the name to
`init.sh` and `doctor.sh`.

**Adding a simulator:** add a `COMPILE` and `EXEC` branch in `flow/make/sim.mk`, then add
the name to `init.sh` and `doctor.sh`.

## License

By contributing, you agree that your contribution is released under the project's
[MIT license](LICENSE).
