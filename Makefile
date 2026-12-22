# RTL project entry point. Run `make help` for the targets.
#
# Settings come from project.yml (see flow/config/yaml2mk.awk); anything
# given on the command line wins, e.g. `make sim SIM_TOOL=verilator`.

ROOT      := $(patsubst %/,%,$(dir $(abspath $(firstword $(MAKEFILE_LIST)))))
FLOW_DIR  := $(ROOT)/flow
BUILD_DIR := $(ROOT)/build

.DEFAULT_GOAL := help

include $(FLOW_DIR)/make/common.mk
include $(FLOW_DIR)/make/sim.mk
include $(FLOW_DIR)/make/lint.mk
include $(FLOW_DIR)/make/synth.mk
