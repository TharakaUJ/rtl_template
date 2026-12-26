# Yosys flow: generic (device-independent) synthesis and cell statistics.
# Quick feedback on size and structure; use quartus or vivado for a real FPGA build.

YOSYS_DIR := $(BUILD_DIR)/yosys
Y_STAT    := $(YOSYS_DIR)/stat.txt
Y_SCRIPT  := read_verilog -sv $(addprefix -D,$(DEFINES)) $(addprefix -I$(ROOT)/,$(INCDIRS)) $(addprefix $(ROOT)/,$(RTL_FILES)); \
             synth -top $(PROJECT_TOP); \
             tee -o $(Y_STAT) stat; \
             write_verilog -noattr $(YOSYS_DIR)/netlist.v; \
             write_json $(YOSYS_DIR)/netlist.json

.PHONY: synth fpga program gui reports FORCE

##@ Synthesis (Yosys)

synth: $(Y_STAT) ## Generic synthesis: build/yosys/{stat.txt,netlist.v,netlist.json}
	@cat $(Y_STAT)

fpga program gui: ## (not available: generic synthesis has no device)
	@echo "'make $@' needs a vendor flow: set synth.tool to quartus or vivado"; exit 1

reports: $(Y_STAT) ## Copy the cell statistics to reports/yosys/
	@mkdir -p $(ROOT)/reports/yosys
	cp $(Y_STAT) $(ROOT)/reports/yosys/

# Rewritten only when the top module changes, which reruns synthesis
$(YOSYS_DIR)/config: FORCE
	@mkdir -p $(YOSYS_DIR)
	@echo '$(PROJECT_TOP)' | cmp -s - $@ || echo '$(PROJECT_TOP)' > $@
FORCE:

$(Y_STAT): $(YOSYS_DIR)/config $(DESIGN_DEPS)
	cd $(YOSYS_DIR) && yosys -q -l $(YOSYS_DIR)/yosys.log -p '$(Y_SCRIPT)'
