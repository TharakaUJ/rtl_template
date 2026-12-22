# Vivado non-project flow (AMD/Xilinx FPGAs). Set VIVADO if vivado is not on PATH.

VIVADO     ?= vivado
VIVADO_DIR := $(BUILD_DIR)/vivado
V_BUILD    := $(FLOW_DIR)/vivado/build.tcl
# $(call v_run,<stage>): run build.tcl for one stage, log in build/vivado/<stage>.log
v_run      = cd $(VIVADO_DIR) && V_STAGE=$(1) $(VIVADO) -mode batch -nojournal -notrace -source $(V_BUILD) -log $(1).log

export V_ROOT     := $(ROOT)
export V_MANIFEST := $(ROOT)/$(DESIGN_F)
export V_PART     := $(FPGA_DEVICE)
export V_TOP      := $(PROJECT_TOP)
export V_XDC      := $(ROOT)/$(FPGA_SDC)
export V_PINS     := $(ROOT)/$(FPGA_PINS)
export V_BIT      := $(VIVADO_DIR)/$(PROJECT_NAME).bit
V_CONFIG          := $(V_PART)|$(V_TOP)|$(V_XDC)|$(V_PINS)

.PHONY: synth fpga program gui reports FORCE

##@ Synthesis (Vivado)

synth: $(VIVADO_DIR)/synth.dcp ## Synthesize (build/vivado/synth.dcp)
fpga: $(V_BIT) ## Place, route, bitstream and timing report

program: ## Program the board with the existing bitstream
	$(call v_run,program)

gui: $(VIVADO_DIR)/synth.dcp ## Open the latest checkpoint in the Vivado GUI
	cd $(VIVADO_DIR) && V_STAGE=gui $(VIVADO) -mode gui -nojournal -nolog -source $(V_BUILD)

reports: ## Copy utilization and timing reports to reports/vivado/
	@mkdir -p $(ROOT)/reports/vivado
	@for f in $(VIVADO_DIR)/utilization.rpt $(VIVADO_DIR)/timing.rpt; do \
		if [ -f "$$f" ]; then cp "$$f" $(ROOT)/reports/vivado/; echo "copied $$(basename $$f)"; fi; \
	done

# Rewritten only when a setting changes, which reruns synthesis
$(VIVADO_DIR)/config: FORCE
	@mkdir -p $(VIVADO_DIR)
	@echo '$(V_CONFIG)' | cmp -s - $@ || echo '$(V_CONFIG)' > $@
FORCE:

$(VIVADO_DIR)/synth.dcp: $(VIVADO_DIR)/config $(V_MANIFEST) $(addprefix $(ROOT)/,$(RTL_FILES)) $(V_BUILD) $(wildcard $(V_XDC) $(V_PINS))
	$(call v_run,synth)

$(V_BIT): $(VIVADO_DIR)/synth.dcp
	$(call v_run,impl)
