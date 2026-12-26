#!/bin/sh
# init.sh: ask for the project settings and write project.yml.
#
# Defaults come from the environment (the current project.yml, passed by make).
# Press Enter to keep a default. With no terminal on stdin, every default is kept.
#
# Usage: init.sh <path/to/project.yml>

set -eu

out=$1

# ask <var> <question> <default> [choice ...]
ask() {
    var=$1; question=$2; def=$3; shift 3
    while :; do
        if [ $# -gt 0 ]; then
            printf '%s (%s) [%s]: ' "$question" "$(echo "$@" | tr ' ' '|')" "$def"
        else
            printf '%s [%s]: ' "$question" "$def"
        fi
        if ! IFS= read -r ans; then
            ans=""
            echo
        fi
        [ -z "$ans" ] && ans=$def
        case $ans in
            *'#'*|*'"'*|*"'"*) echo "  '#' and quotes are not allowed." ; continue ;;
        esac
        if [ $# -gt 0 ]; then
            ok=0
            for c in "$@"; do [ "$ans" = "$c" ] && ok=1; done
            [ $ok = 1 ] || { echo "  Choose one of: $*"; continue; }
        fi
        [ -n "$ans" ] || { echo "  A value is required."; continue; }
        eval "$var=\$ans"
        return
    done
}

# Valid module name? 'design' is a SystemVerilog keyword, and filelists/design.f is not a test
ident() {
    case $1 in
        design) return 1 ;;
        [A-Za-z_]*) ;;
        *) return 1 ;;
    esac
    case $1 in
        *[!A-Za-z0-9_]*) return 1 ;;
    esac
}

echo "Project setup: press Enter to keep the value in brackets."
echo

while :; do
    ask name "Project name" "${PROJECT_NAME:-my_project}"
    ident "$name" && break
    echo "  Use letters, digits and '_', starting with a letter ('design' is reserved)."
done
while :; do
    ask top "Top-level module" "${PROJECT_TOP:-$name}"
    ident "$top" && break
    echo "  Not a valid module name."
done
# A new top module gets its own test by default
[ "$top" = "${PROJECT_TOP:-}" ] || SIM_TEST=$top
ask sim_tool  "Simulator"           "${SIM_TOOL:-iverilog}"   iverilog verilator
while :; do
    ask sim_test "Default test" "${SIM_TEST:-$top}"
    ident "$sim_test" && break
    echo "  Not a valid test name."
done
ask waves     "Waveform format"     "${SIM_WAVES:-fst}"       fst vcd none
ask synth     "Synthesis tool"      "${SYNTH_TOOL:-yosys}"    yosys quartus vivado

# FPGA settings: ask only when a vendor tool is selected, otherwise keep the current values
family=${FPGA_FAMILY:-Cyclone IV E}
device=${FPGA_DEVICE:-EP4CE115F29C7}
sdc=${FPGA_SDC:-constraints/top.sdc}
pins=${FPGA_PINS:-constraints/top_pins.tcl}
case $synth in
    quartus)
        case $device in xc*) family="Cyclone IV E"; device="EP4CE115F29C7"
                             sdc="constraints/top.sdc"; pins="constraints/top_pins.tcl" ;; esac
        ask family "FPGA family"         "$family"
        ask device "FPGA device"         "$device"
        ask sdc    "Timing constraints"  "$sdc"
        ask pins   "Pin assignments"     "$pins"
        ;;
    vivado)
        case $device in xc*) ;; *) family="Artix-7"; device="xc7a35tcpg236-1"
                                   sdc="constraints/top.xdc"; pins="constraints/top_pins.xdc" ;; esac
        ask family "FPGA family"         "$family"
        ask device "FPGA part"           "$device"
        ask sdc    "Timing constraints"  "$sdc"
        ask pins   "Pin constraints"     "$pins"
        ;;
esac

tmp=$out.tmp

# kv <key> <value> [comment]: one indented line, comments aligned
kv() {
    if [ $# -gt 2 ]; then
        printf '  %-22s # %s\n' "$1: $2" "$3"
    else
        printf '  %s\n' "$1: $2"
    fi
}

{
    echo "# Project configuration."
    echo "#"
    echo "# Read by flow/config/yaml2mk.awk, which supports a small YAML subset:"
    echo "# at most two levels, scalar values or inline lists [a, b], '#' comments."
    echo "# Each key becomes a Make variable: sim.tool -> SIM_TOOL."
    echo "# Override any of them on the command line: make sim SIM_TOOL=verilator"
    echo "# Regenerate interactively with: make init"
    echo
    echo "project:"
    kv name     "$name"
    kv top      "$top"      "top-level design module (synthesis)"
    echo
    echo "sim:"
    kv tool     "$sim_tool" "iverilog | verilator"
    kv test     "$sim_test" "default TEST: filelists/<test>.f, testbench tb_<test>"
    kv waves    "$waves"    "vcd | fst | none"
    echo
    echo "synth:"
    kv tool     "$synth"    "yosys | quartus | vivado"
    echo
    echo "fpga:"
    kv family   "$family"
    kv device   "$device"
    kv sdc      "$sdc"
    kv pins     "$pins"
} > "$tmp"

echo
echo "----- $out -----"
sed -n '/^project:/,$p' "$tmp"
echo "----------------"

if [ -f "$out" ] && cmp -s "$tmp" "$out"; then
    rm -f "$tmp"
    echo "No changes to $out."
else
    yn=y
    if [ -f "$out" ]; then
        printf 'Overwrite %s? [y/N]: ' "$out"
        IFS= read -r yn || yn=""
    fi
    case $yn in
        y|Y|yes) mv "$tmp" "$out"; echo "Wrote $out." ;;
        *)       rm -f "$tmp"; echo "Kept the existing $out." ;;
    esac
fi

# Starter files for the top module and the default test, only if none of them exist
root=$(dirname "$out")
rtl=rtl/$top.sv
tb=tb/tb_$sim_test.sv
fl=filelists/$sim_test.f
if [ ! -e "$root/$rtl" ] && [ ! -e "$root/$tb" ] && [ ! -e "$root/$fl" ]; then
    printf 'Create starter files %s, %s, %s? [Y/n]: ' "$rtl" "$tb" "$fl"
    IFS= read -r yn || yn=""
    case $yn in
        n|N|no) ;;
        *)
            mkdir -p "$root/rtl" "$root/tb" "$root/filelists"
            sed "s/__TOP__/$top/g" "$(dirname "$0")/../templates/module.sv" > "$root/$rtl"
            sed "s/__TOP__/$top/g; s/__TEST__/$sim_test/g" "$(dirname "$0")/../templates/tb.sv" > "$root/$tb"
            printf '%s\n%s\n' "$rtl" "$tb" > "$root/$fl"
            design=$root/filelists/design.f
            # End an unterminated last line first, or the new path would be joined to it
            if [ -s "$design" ] && [ -n "$(tail -c 1 "$design")" ]; then echo >> "$design"; fi
            grep -qx "$rtl" "$design" 2>/dev/null || echo "$rtl" >> "$design"
            echo "Created $rtl, $tb, $fl and added $rtl to filelists/design.f."
            echo "Write the design, replace the TODO in $tb with checks, then: make run"
            ;;
    esac
fi

echo "Run 'make config' to check the settings, 'make doctor' for the tools."
