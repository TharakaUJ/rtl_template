# Simulation: Icarus Verilog or Verilator.
#
# A test <name> is filelists/<name>.f (paths from the project root) with top module
# tb_<name>. It passes if the simulator exits with 0 and prints "TEST PASSED".
# $error also fails it: Verilator exits non-zero, Icarus only prints "ERROR: ".
# design.f is not a test: it lists the whole design, for lint and synthesis.

TEST    ?= $(SIM_TEST)
TESTS   := $(filter-out design,$(basename $(notdir $(wildcard $(ROOT)/filelists/*.f))))

SIM_DIR := $(BUILD_DIR)/sim/$(SIM_TOOL)/$(TEST)
SIM_LOG := $(SIM_DIR)/sim.log
WAVES   := $(SIM_DIR)/waves.$(SIM_WAVES)
TB_TOP  := tb_$(TEST)
FLIST   := filelists/$(TEST).f

ifneq ($(CONFIG_VARS),)
ifeq ($(filter fst vcd none,$(SIM_WAVES)),)
  $(error Unknown SIM_WAVES '$(SIM_WAVES)': use fst, vcd or none)
endif
endif

ifneq ($(SIM_WAVES),none)
  PLUSARGS := +dumpfile=$(WAVES)
endif

ifeq ($(SIM_TOOL),iverilog)
  COMPILE := iverilog -g2012 -Wall -s $(TB_TOP) -o $(SIM_DIR)/sim.vvp -c $(FLIST)
  EXEC    := vvp -n $(SIM_DIR)/sim.vvp $(if $(filter fst,$(SIM_WAVES)),-fst) $(PLUSARGS)
else ifeq ($(SIM_TOOL),verilator)
  TRACE   := $(if $(filter fst,$(SIM_WAVES)),--trace-fst,$(if $(filter vcd,$(SIM_WAVES)),--trace))
  COMPILE := verilator --binary --timing $(TRACE) -j 0 -Wno-fatal \
             --top-module $(TB_TOP) -Mdir $(SIM_DIR)/obj -o sim -f $(FLIST)
  EXEC    := $(SIM_DIR)/obj/sim $(PLUSARGS)
else ifneq ($(CONFIG_VARS),)   # skip until build/config.mk is loaded
  $(error Unknown SIM_TOOL '$(SIM_TOOL)': use iverilog or verilator)
endif

WAVE_VIEWER ?= $(firstword $(shell command -v surfer gtkwave 2>/dev/null))

.PHONY: sim run sim_all waves

##@ Simulation

sim: ## Compile TEST (default from project.yml)
	@test -f $(ROOT)/$(FLIST) || { echo "No $(FLIST). Tests: $(TESTS)"; exit 1; }
	@mkdir -p $(SIM_DIR)
	cd $(ROOT) && $(COMPILE)

run: sim ## Compile and run TEST, check for "TEST PASSED"
	cd $(ROOT) && $(EXEC) 2>&1 | tee $(SIM_LOG)
	@grep -q 'TEST PASSED' $(SIM_LOG) || { echo "FAIL: $(TEST) did not print TEST PASSED"; exit 1; }
	@! grep -q '^ERROR: ' $(SIM_LOG) || { echo "FAIL: $(TEST) reported an error"; exit 1; }

sim_all: ## Run every test in filelists/ (all but design.f), summary in build/sim/<tool>/regress.txt
	@[ -n "$(TESTS)" ] || { echo "No tests in filelists/"; exit 1; }; \
	mkdir -p $(BUILD_DIR)/sim/$(SIM_TOOL); \
	report=$(BUILD_DIR)/sim/$(SIM_TOOL)/regress.txt; : > $$report; fail=0; \
	for t in $(TESTS); do \
		log=$(BUILD_DIR)/sim/$(SIM_TOOL)/$$t.log; \
		if $(MAKE) --no-print-directory run TEST=$$t > $$log 2>&1; then r=PASS; else r=FAIL; fail=1; fi; \
		printf '%s  %s\n' $$r $$t | tee -a $$report; \
		[ $$r = PASS ] || echo "      see $$log"; \
	done; \
	echo "$$(grep -c '^PASS' $$report)/$(words $(TESTS)) passed ($(SIM_TOOL))"; \
	exit $$fail

waves: ## Open the waveform of TEST (run it first)
	@test -f $(WAVES) || { echo "No $(WAVES). Run 'make run TEST=$(TEST)' (with SIM_WAVES != none)"; exit 1; }
	@test -n "$(WAVE_VIEWER)" || { echo "No viewer found: install surfer or gtkwave, or set WAVE_VIEWER"; exit 1; }
	$(WAVE_VIEWER) $(WAVES)
