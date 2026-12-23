# Open-source toolchain for `make <target> DOCKER=1`: Icarus, Verilator, Yosys.
# Quartus and Vivado are not included (size and licensing); run those natively.
FROM ubuntu:24.04

# g++ and zlib1g-dev: Verilator compiles its simulations, with FST waves
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
        make gawk git g++ zlib1g-dev iverilog verilator yosys \
 && apt-get clean

# The container runs as the calling user, who has no home directory in the image
ENV HOME=/tmp
