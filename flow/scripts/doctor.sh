#!/bin/sh
# doctor.sh: report installed tools and their versions.
# Exits non-zero if a tool selected in project.yml (SIM_TOOL, SYNTH_TOOL) is missing.

missing_selected=0

ver() {
    # Print the first line that has a version number, else the first line; skip warnings
    "$@" 2>&1 | awk '/^WARNING/ || !NF { next }
                     line == "" { line = $0 }
                     /[0-9]\.[0-9]/ { line = $0; exit }
                     END { print substr(line, 1, 46) }'
}

check() {
    # check <label> <binary> <selected:0|1> <version command...>
    label=$1; bin=$2; selected=$3; shift 3
    path=$(command -v "$bin" 2>/dev/null)
    mark=" "
    [ "$selected" = 1 ] && mark="*"
    if [ -n "$path" ]; then
        printf '  %s \033[32m%-10s\033[0m %-48s %s\n' "$mark" "$label" "$(ver "$@")" "$path"
    else
        printf '  %s \033[31m%-10s\033[0m %s\n' "$mark" "$label" "not found"
        [ "$selected" = 1 ] && missing_selected=1
    fi
}

is() { [ "$1" = "$2" ] && echo 1 || echo 0; }

echo "Core"
check make       make        1 make --version
check awk        awk         1 awk --version
check git        git         0 git --version

echo "Simulation"
check iverilog   iverilog    "$(is "$SIM_TOOL" iverilog)"  iverilog -V
check verilator  verilator   "$(is "$SIM_TOOL" verilator)" verilator --version

echo "Waveforms"
check gtkwave    gtkwave     0 gtkwave --version
check surfer     surfer      0 surfer --version

echo "Lint"
check verilator  verilator   0 verilator --version
check verible    verible-verilog-lint 0 verible-verilog-lint --version

echo "Synthesis"
check yosys      yosys       "$(is "$SYNTH_TOOL" yosys)"   yosys -V
check quartus    quartus_sh  "$(is "$SYNTH_TOOL" quartus)" quartus_sh --version
check vivado     vivado      "$(is "$SYNTH_TOOL" vivado)"  vivado -version

echo "Containers"
check docker     docker      0 docker --version

echo
echo "  * = selected in project.yml (SIM_TOOL=$SIM_TOOL, SYNTH_TOOL=$SYNTH_TOOL)"

if [ "$missing_selected" = 1 ]; then
    echo "A selected tool is missing." >&2
    exit 1
fi
