# Synthesis: includes the flow for SYNTH_TOOL (yosys, quartus, vivado).
# Every flow provides synth, fpga, program, gui and reports.

ifneq ($(wildcard $(FLOW_DIR)/make/$(SYNTH_TOOL).mk),)
  include $(FLOW_DIR)/make/$(SYNTH_TOOL).mk
else ifneq ($(CONFIG_VARS),)
  $(error Unknown SYNTH_TOOL '$(SYNTH_TOOL)': use yosys, quartus or vivado)
endif
