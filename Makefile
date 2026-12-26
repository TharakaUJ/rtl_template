# RTL project entry point. Run `make help` for the targets.
#
# Settings come from project.yml (see flow/config/yaml2mk.awk); anything
# given on the command line wins, e.g. `make sim SIM_TOOL=verilator`.

ROOT      := $(patsubst %/,%,$(dir $(abspath $(firstword $(MAKEFILE_LIST)))))
FLOW_DIR  := $(ROOT)/flow
BUILD_DIR := $(ROOT)/build$(if $(filter 1,$(DOCKER)),/docker)

.DEFAULT_GOAL := help

# DOCKER=1 hands the targets to a container, except those that need the host
HOST_GOALS := $(filter waves docker_image,$(MAKECMDGOALS))
IN_DOCKER  := $(if $(filter 1,$(DOCKER)),$(if $(HOST_GOALS),0,1),0)
ifeq ($(DOCKER),1)
ifneq ($(and $(HOST_GOALS),$(filter-out $(HOST_GOALS),$(MAKECMDGOALS))),)
  $(error With DOCKER=1, run '$(HOST_GOALS)' in a separate make command)
endif
endif

ifneq ($(IN_DOCKER),1)
  include $(FLOW_DIR)/make/common.mk
  include $(FLOW_DIR)/make/sim.mk
  include $(FLOW_DIR)/make/lint.mk
  include $(FLOW_DIR)/make/synth.mk
endif
include $(FLOW_DIR)/make/docker.mk
