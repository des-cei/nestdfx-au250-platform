set_param general.maxThreads 8
set loc ./A1
set rp floorplan_static_i/reconfig_base_inst_0/U0

file delete -force $loc
file mkdir $loc/reports

# Argument 0 is the locked A0 checkpoint. Load the synthesized RM into
# the fixed A1 partition whose interface is defined by reconfig_base_inst.vhd.
open_checkpoint [lindex $argv 0]
read_checkpoint -cell [get_cells $rp] ../synthesis/reconfig.dcp

# Implement the design.
opt_design
place_design -directive Explore
phys_opt_design -directive AggressiveFanoutOpt
route_design -directive Explore
phys_opt_design -directive AggressiveExplore

report_utilization -file $loc/reports/utilization.rpt
report_timing_summary -delay_type min_max -report_unconstrained -file $loc/reports/timing_summary.rpt
write_checkpoint -force $loc/top_A1_locked.dcp
close_project
