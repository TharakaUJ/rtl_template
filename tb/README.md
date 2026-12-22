# tb/

Testbenches, one per test: `tb_<name>.sv` with top module `tb_<name>`.
Each must be self-checking: print `TEST PASSED` at the end, or call `$fatal` on failure.
