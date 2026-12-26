# Lint: Verilator -Wall on the design in filelists/design.f, plus Verible if installed.
# Every top-level module in design.f is checked (MULTITOP is allowed).

DESIGN_F   := filelists/design.f
# design.f without comments, split into source files, +incdir+ and +define+ entries
DESIGN_TOKENS := $(shell sed 's@//.*@@' $(ROOT)/$(DESIGN_F) 2>/dev/null | tr -d '\r')
RTL_FILES  := $(filter-out +% -%,$(filter %.sv %.v,$(DESIGN_TOKENS)))
INCDIRS    := $(subst +, ,$(patsubst +incdir+%,%,$(filter +incdir+%,$(DESIGN_TOKENS))))
DEFINES    := $(subst +, ,$(patsubst +define+%,%,$(filter +define+%,$(DESIGN_TOKENS))))
# Synthesis reruns when one of these changes: sources, and headers beside them or in +incdir+
HEADERS    := $(wildcard $(foreach d,$(sort $(patsubst %/,%,$(dir $(RTL_FILES)) $(INCDIRS))),$(ROOT)/$(d)/*.svh $(ROOT)/$(d)/*.vh))
DESIGN_DEPS := $(ROOT)/$(DESIGN_F) $(addprefix $(ROOT)/,$(RTL_FILES)) $(HEADERS)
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
