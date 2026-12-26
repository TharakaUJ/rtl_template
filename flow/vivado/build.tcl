# build.tcl: Vivado non-project flow. Settings come from the environment (vivado.mk).
#   V_STAGE=synth    read sources, synthesize          -> synth.dcp
#   V_STAGE=impl     place, route, bitstream           -> route.dcp, <top>.bit
#   V_STAGE=program  program the first device on the first JTAG target
#   V_STAGE=gui      open the latest checkpoint (run with -mode gui)

foreach v {STAGE ROOT MANIFEST PART TOP XDC PINS BIT} {
    set [string tolower $v] $::env(V_$v)
}

# Read sources from a .f file list (same format as the simulators use)
proc read_filelist {root manifest} {
    set fh [open $manifest r]
    while {[gets $fh line] >= 0} {
        regsub {(//|#).*$} $line "" line
        foreach tok [regexp -all -inline {\S+} $line] {
            if {[regexp {^\+incdir\+(.*)$} $tok -> dirs]} {
                foreach d [split $dirs +] {
                    if {$d ne ""} { lappend ::incdirs [file join $root $d] }
                }
            } elseif {[regexp {^\+define\+(.*)$} $tok -> defs]} {
                foreach d [split $defs +] { if {$d ne ""} { lappend ::defines $d } }
            } elseif {[string match {[-+]*} $tok]} {
                puts "Warning: ignoring unsupported file list option: $tok"
            } else {
                set path [file join $root $tok]
                switch -- [string tolower [file extension $path]] {
                    .sv           { read_verilog -sv $path }
                    .v            { read_verilog $path }
                    .vhd - .vhdl  { read_vhdl $path }
                    .svh - .vh    { }
                    default       { puts "Warning: unknown file type: $path" }
                }
            }
        }
    }
    close $fh
}

proc read_constraints {xdc pins} {
    foreach f [list $xdc $pins] {
        if {[file exists $f]} { read_xdc $f } else { puts "Warning: no constraints file $f" }
    }
}

switch -- $stage {
    synth {
        set ::incdirs {}
        set ::defines {}
        read_filelist $root $manifest
        read_constraints $xdc $pins
        synth_design -top $top -part $part -include_dirs $::incdirs -verilog_define $::defines
        write_checkpoint -force synth.dcp
        report_utilization -file utilization_synth.rpt
    }
    impl {
        file delete -force $bit   ;# never leave an old bitstream behind a failed build
        open_checkpoint synth.dcp
        opt_design
        place_design
        route_design
        write_checkpoint -force route.dcp
        report_utilization    -file utilization.rpt
        report_timing_summary -file timing.rpt
        if {[string match "*Timing constraints are not met*" [report_timing_summary -return_string]]} {
            error "Timing constraints are not met, no bitstream written. See [file normalize timing.rpt]"
        }
        if {![file exists $pins]} {
            # Lets the example build without a board: pins are left to the tool
            puts "Warning: no pin constraints; unconstrained I/O allowed for this bitstream"
            set_property SEVERITY {Warning} [get_drc_checks {NSTD-1 UCIO-1}]
        }
        write_bitstream -force $bit
    }
    program {
        open_hw_manager
        connect_hw_server
        open_hw_target
        set dev [lindex [get_hw_devices] 0]
        current_hw_device $dev
        set_property PROGRAM.FILE $bit $dev
        program_hw_devices $dev
        close_hw_manager
    }
    gui {
        if {[file exists route.dcp]} { open_checkpoint route.dcp } else { open_checkpoint synth.dcp }
    }
    default { error "Unknown V_STAGE '$stage'" }
}
