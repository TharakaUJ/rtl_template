# Quartus flow (Intel FPGAs), adapted from attention-hardware-accl.
# Each step leaves a stamp, so only what changed is rerun.

QUARTUS_DIR := $(BUILD_DIR)/quartus
Q_OUT       := $(QUARTUS_DIR)/output_files
Q_STAMP     := $(QUARTUS_DIR)/.stamp
Q_SOF       := $(Q_OUT)/$(PROJECT_NAME).sof
Q_FLAGS     := --read_settings_files=on --write_settings_files=off
Q_RUN       := cd $(QUARTUS_DIR) &&
CABLE       ?= USB-Blaster

# Settings passed to setup.tcl through the environment, so spaces survive
export Q_PROJECT  := $(PROJECT_NAME)
export Q_ROOT     := $(ROOT)
export Q_MANIFEST := $(ROOT)/$(DESIGN_F)
export Q_FAMILY   := $(FPGA_FAMILY)
export Q_DEVICE   := $(FPGA_DEVICE)
export Q_TOP      := $(PROJECT_TOP)
export Q_SDC      := $(ROOT)/$(FPGA_SDC)
export Q_PINS     := $(ROOT)/$(FPGA_PINS)
Q_CONFIG          := $(Q_PROJECT)|$(Q_FAMILY)|$(Q_DEVICE)|$(Q_TOP)|$(Q_SDC)|$(Q_PINS)

.PHONY: synth fpga program gui reports FORCE
.NOTPARALLEL:

##@ Synthesis (Quartus)

synth: $(Q_STAMP)/synth ## Analysis and synthesis
fpga: $(Q_STAMP)/asm ## Fit, timing analysis and bitstream (.sof); fails if timing is not met

program: ## Program the board with the existing .sof (CABLE=USB-Blaster)
	$(Q_RUN) quartus_pgm -c "$(CABLE)" -m jtag -o "p;$(Q_SOF)"

gui: $(Q_STAMP)/setup ## Open the project in the Quartus GUI
	$(Q_RUN) quartus $(PROJECT_NAME)

reports: ## Copy the summaries of the last build to reports/quartus/
	@mkdir -p $(ROOT)/reports/quartus
	@for f in $(Q_OUT)/*.summary; do \
		if [ -f "$$f" ]; then cp "$$f" $(ROOT)/reports/quartus/; echo "=== $$(basename $$f)"; cat "$$f"; fi; \
	done

# Rewritten only when a setting changes, which reruns setup
$(Q_STAMP)/config: FORCE
	@mkdir -p $(Q_STAMP)
	@echo '$(Q_CONFIG)' | cmp -s - $@ || echo '$(Q_CONFIG)' > $@
FORCE:

$(Q_STAMP)/setup: $(Q_STAMP)/config $(ROOT)/$(DESIGN_F) $(FLOW_DIR)/quartus/setup.tcl $(wildcard $(Q_SDC) $(Q_PINS))
	$(Q_RUN) quartus_sh -t $(FLOW_DIR)/quartus/setup.tcl
	@touch $@

$(Q_STAMP)/synth: $(Q_STAMP)/setup $(DESIGN_DEPS)
	$(Q_RUN) quartus_map $(PROJECT_NAME) $(Q_FLAGS)
	@touch $@

$(Q_STAMP)/fit: $(Q_STAMP)/synth
	@rm -f $(Q_SOF)   # never leave an old bitstream behind a failed build
	$(Q_RUN) quartus_fit $(PROJECT_NAME) $(Q_FLAGS)
	@touch $@

# Without an SDC file Quartus assumes a 1 GHz clock, so slack is checked only with one
$(Q_STAMP)/sta: $(Q_STAMP)/fit
	$(Q_RUN) quartus_sta $(PROJECT_NAME)
	@if [ -f '$(Q_SDC)' ] && grep -q '^Slack *: *-' $(Q_OUT)/$(PROJECT_NAME).sta.summary; then \
		echo "Timing constraints are not met, no bitstream written. See $(Q_OUT)/$(PROJECT_NAME).sta.rpt"; exit 1; \
	fi
	@touch $@

$(Q_STAMP)/asm: $(Q_STAMP)/sta
	$(Q_RUN) quartus_asm $(PROJECT_NAME) $(Q_FLAGS)
	@touch $@
