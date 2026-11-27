# Export only the A1 partition, then convert it to the raw SMAPx32 BIN
# expected by the userspace HBICAP loader. Keep byte swapping disabled.
file mkdir A1_level1 ../bin
open_checkpoint ../implementation_A1/A1/top_A1_locked.dcp
write_bitstream -force -cell floorplan_static_i/reconfig_base_inst_0/U0 A1_level1/top_A1_reconfig.bit
write_cfgmem -force -disablebitswap -interface SMAPx32 -format BIN -loadbit {up 0x0 A1_level1/top_A1_reconfig.bit} -file ../bin/top_A1_reconfig.bin
close_project
