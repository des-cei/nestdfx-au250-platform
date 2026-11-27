# Clock and timing reports.
proc report_platform {directory prefix full freq_mhz} {
    foreach {pin period} [list \
        floorplan_static_i/clk_wiz_0/clk_out1 [expr {1000.0 / $freq_mhz}] \
        floorplan_static_i/clk_wiz_0/clk_out2 10.000 \
        floorplan_static_i/clk_wiz_0/clk_out3 20.000] {
        set clocks [get_clocks -of_objects [get_pins $pin]]
        if {[llength $clocks] != 1} {error "Expected exactly one propagated clock on $pin, got $clocks"}
        set actual [get_property PERIOD $clocks]
        if {abs($actual - $period) > 0.001} {error "Unexpected period on $pin: $actual, expected $period"}
    }
    report_clocks -file $directory/${prefix}clocks.rpt
    check_timing -verbose -file $directory/${prefix}check_timing.rpt
    report_timing_summary -delay_type min_max -report_unconstrained -file $directory/${prefix}timing_summary.rpt
    if {!$full} {return}
    report_route_status -file $directory/route_status.rpt
    report_clock_interaction -file $directory/clock_interaction.rpt
    report_cdc -details -file $directory/cdc.rpt
    report_bus_skew -file $directory/bus_skew.rpt
    report_exceptions -coverage -file $directory/exceptions_coverage.rpt
    report_methodology -file $directory/methodology.rpt
    report_timing -delay_type max -max_paths 50 -nworst 3 -path_type full_clock_expanded -input_pins -nets -file $directory/worst_setup.rpt
    report_timing -delay_type min -max_paths 30 -nworst 3 -path_type full_clock_expanded -input_pins -nets -file $directory/worst_hold.rpt
    set sr [filter [all_registers] {NAME !~ floorplan_static_i/reconfig_base_inst_0/U0/*}]
    set rr [filter [all_registers] {NAME =~ floorplan_static_i/reconfig_base_inst_0/U0/*}]
    report_timing -from $sr -to $sr -delay_type max -max_paths 50 -nworst 3 -path_type full_clock_expanded -input_pins -nets -file $directory/static_setup.rpt
    report_timing -from $sr -to $sr -delay_type min -max_paths 30 -path_type full_clock_expanded -input_pins -nets -file $directory/static_hold.rpt
    if {[llength $rr]} {
        report_timing -from $sr -to $rr -delay_type max -max_paths 30 -path_type full_clock_expanded -file $directory/static_to_rm.rpt
        report_timing -from $rr -to $sr -delay_type max -max_paths 30 -path_type full_clock_expanded -file $directory/rm_to_static.rpt
        report_timing -from $rr -to $rr -delay_type max -max_paths 30 -path_type full_clock_expanded -file $directory/rm_internal.rpt
    }
    foreach block {dfx_axi_shutdown_man_2 axi_hbicap_0 cms_subsystem_0 axi_smartconnect_data} {
        set regs [filter [all_registers] "NAME =~ floorplan_static_i/$block/*"]
        if {[llength $regs]} {
            report_timing -to $regs -delay_type max -max_paths 20 -path_type full_clock_expanded -input_pins -nets -file $directory/${block}_to.rpt
            report_timing -from $regs -delay_type max -max_paths 20 -path_type full_clock_expanded -input_pins -nets -file $directory/${block}_from.rpt
        }
    }
}
