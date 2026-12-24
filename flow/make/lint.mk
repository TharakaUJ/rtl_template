# Lint: Verilator -Wall on the design in filelists/design.f, plus Verible if installed.
# Every top-level module in design.f is checked (MULTITOP is allowed).

DESIGN_F   := filelists/design.f
RTL_FILES  := $(shell sed 's@//.*@@' $(ROOT)/$(DESIGN_F) 2>/dev/null | grep -E '\.s?v$$')
VERIBLE    := $(shell command -v verible-verilog-lint 2>/dev/null)

.PHONY: lint

##@ Lint

lint: ## Lint filelists/design.f with Verilator -Wall (and Verible if installed)
	cd $(ROOT) && verilator --lint-only -Wall -Wno-MULTITOP -f $(DESIGN_F)
ifneq ($(VERIBLE),)
	cd $(ROOT) && $(VERIBLE) $(RTL_FILES)
else
	@echo "(verible-verilog-lint not found; skipped style lint)"
endif
	@echo "Lint clean."
