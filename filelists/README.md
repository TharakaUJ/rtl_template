# filelists/

Lists of source files, one path per line, relative to the project root.

- `design.f`: the whole synthesizable design, in compile order, without testbenches.
  Lint and synthesis read it. It may also contain `+incdir+<dir>`, `+define+<NAME>=<value>`
  and `//` comments.
- Every other `<name>.f` is a test: the design files it needs plus `tb/tb_<name>.sv`.
  `make run TEST=<name>` runs it, and `make sim_all` runs them all.
