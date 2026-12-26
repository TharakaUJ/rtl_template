# Shared setup: configuration, help, doctor, clean.
# Included by the root Makefile, which defines ROOT, FLOW_DIR and BUILD_DIR.

# bash with pipefail, so `sim | tee log` fails when the simulator fails
SHELL        := bash
.SHELLFLAGS  := -o pipefail -c

PROJECT_FILE := $(ROOT)/project.yml
CONFIG_MK    := $(BUILD_DIR)/config.mk
YAML2MK      := $(FLOW_DIR)/config/yaml2mk.awk

# Regenerated whenever project.yml or the parser changes; Make then restarts
# and reads the fresh values.
$(CONFIG_MK): $(PROJECT_FILE) $(YAML2MK)
	@mkdir -p $(@D)
	@awk -f $(YAML2MK) $(PROJECT_FILE) > $@.tmp && mv $@.tmp $@ || { rm -f $@.tmp; exit 1; }

# Without project.yml only `make init` (and help/clean) are useful
ifneq ($(wildcard $(PROJECT_FILE)),)
include $(CONFIG_MK)
else ifneq ($(filter-out init help clean,$(MAKECMDGOALS)),)
$(error No project.yml. Run `make init` to create one)
endif

.PHONY: help init config doctor clean

##@ General

help: ## Show this help
	@awk 'BEGIN { FS = ":.*## " } \
		/^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5); next } \
		/^[a-zA-Z0-9_.-]+:.*## / { printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2 }' \
		$(filter-out $(CONFIG_MK),$(MAKEFILE_LIST))
	@echo

init: ## Create or update project.yml by answering a few questions
	@$(foreach v,$(CONFIG_VARS),$(v)='$($(v))') sh $(FLOW_DIR)/scripts/init.sh $(PROJECT_FILE)

config: ## Print the settings read from project.yml (after overrides)
	@$(foreach v,$(CONFIG_VARS),printf '  %-16s = %s\n' '$(v)' '$($(v))';)

doctor: ## Check which tools are installed, and that the selected ones exist
	@SIM_TOOL='$(SIM_TOOL)' SYNTH_TOOL='$(SYNTH_TOOL)' sh $(FLOW_DIR)/scripts/doctor.sh

clean: ## Remove build/
	rm -rf $(BUILD_DIR)
