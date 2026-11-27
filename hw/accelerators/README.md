# Accelerators

Each hardware accelerator has its own directory and
`project_gen_reconfig.tcl`. Its host program lives under
`sw/accelerators/`. The hardware and host use the same name by convention.
Run `make list_accelerators` from the repository root to see the hardware
examples and any new accelerators you have added.

- [Timer/BRAM](timer_bram/README.md) exercises AXI-Lite control and XDMA access to BRAM.
- [DDR scale](ddr_scale_hls/README.md) uses an HLS accelerator to read and write DDR.

## Create an accelerator

Copy the timer example and its C host from the repository root. Generate
the project first so you can inspect the starter in Vivado before
building a partial.

```sh
cp -r hw/accelerators/timer_bram hw/accelerators/my_timer
cp sw/accelerators/timer_bram.c sw/accelerators/my_timer.c
make -C hw vivado_dfx_proj FREQ=200 ACCEL=my_timer
vivado build/200mhz/my_timer/dfx_prj/reconfig_prj/reconfig.xpr
```

For an accelerator that reads or writes DDR itself, copy the DDR scale
example and its host instead. It already shows how to connect an HLS AXI
master through SmartConnect to the shell.

## Edit the block design

Inside `reconfig_base_inst_bd`, replace the example logic with your
peripherals or custom IP. The timer starter is a good reference for wiring
a register bank to `S00_AXI_0` and a local memory to `S00_AXI_1`. Use the
DDR scale starter for the `M00_AXI_0` data path. Keep the starter's
connections on shell ports your design does not use until you have an
appropriate idle master or slave that completes requests.

Connect your IP to the A1 clock and active-low reset as the starter does.
Assign the register and memory segments in **Address Editor** and keep
them within the [shell's address windows](../images/README.md). Then
validate, save and export the design using the
[Vivado project guide](../dfx_prj/README.md#edit-and-save-the-design).

## Adapt the exported Tcl

Bring the edited block design back into your copied
`project_gen_reconfig.tcl`. Use the export to update the IP instances,
connections and address assignments in `create_root_design`. Update the
IP list near the top of the script if you add or remove IP. Keep the
project setup and wrapper steps from the starter.

1. **Project and hierarchy.** The build expects the project name
   `reconfig` in `./reconfig_prj`, the U250 part `xcu250-figd2104-2L-e`
   and the block design name `reconfig_base_inst_bd`. Vivado generates
   the BD wrapper. The fixed VHDL wrapper instantiates it.

   ```text
   reconfig_base_inst                 fixed VHDL synthesis top
   └── reconfig_base_inst_bd_wrapper  generated Vivado wrapper
       └── reconfig_base_inst_bd      your block design
   ```

2. **Clock and reset.** Keep `set freq_mhz [lindex $argv 0]` at script
   scope and use `[expr {$::freq_mhz * 1000000}]` for the BD clock rate
   in Hz. Make passes the selected `FREQ` in MHz. Keep the association
   between `s_axi_aclk`, all three AXI interfaces and `s_axi_aresetn`.
3. **Shell-facing AXI ports.** Keep `S00_AXI_0` at 32-bit AXI-Lite,
   `S00_AXI_1` at 32-bit AXI4 and `M00_AXI_0` at 512-bit AXI4 with
   32-bit addresses. Copy the complete interface definitions from the
   starter. The internal `M00_AXI_0` has its AXI USER widths set to zero.
   The fixed VHDL wrapper supplies the shell-facing `aruser` and
   `awuser` outputs and drives them to zero. An internal IP can use a
   different data width if an interconnect or converter adapts it.
4. **Wrapper and synthesis top.** Keep the following sequence at the
   end of the starter after the block-design procedure has been defined.
   The path to the fixed wrapper is relative to the accelerator Tcl.

   ```tcl
   create_root_design ""

   set bd_file [get_files reconfig_base_inst_bd.bd]
   set_property REGISTERED_WITH_MANAGER 1 $bd_file
   set_property SYNTH_CHECKPOINT_MODE Hierarchical $bd_file

   set bd_wrapper_path [make_wrapper -fileset sources_1 -files $bd_file -top]
   add_files -norecurse -fileset sources_1 $bd_wrapper_path
   add_files -norecurse -fileset sources_1 \
       [file normalize [file join $script_folder ../../source/hdl/reconfig_base_inst.vhd]]
   set_property top reconfig_base_inst [get_filesets sources_1]
   ```

The [timer generator](timer_bram/project_gen_reconfig.tcl) and
[DDR generator](ddr_scale_hls/project_gen_reconfig.tcl) are working
references. Compare the
[historical Vivado export](project_generation_script_changes/vivado_version.tcl)
with the [adapted example](project_generation_script_changes/edited_dfx_flow.tcl)
to see the project, AXI and wrapper edits together. Use the live starters
for the current interface widths and frequency settings.

### Add RTL, constraints or packaged IP

Keep these files beside your accelerator Tcl. Resolve paths from
`script_folder` so they work when Make runs Vivado from the build
directory. Add RTL before creating a module reference, and add packaged
IP to the catalog before the script checks or instantiates it.

```tcl
add_files -norecurse [file join $script_folder rtl/my_core.v]
add_files -fileset constrs_1 -norecurse [file join $script_folder constraints/my_core.xdc]
set_property ip_repo_paths [list [file join $script_folder hls/export]] [current_project]
update_ip_catalog
```

Use the lines for the files your design needs. For HLS, point
`ip_repo_paths` to the packaged IP directory containing `component.xml`
and regenerate the export when the kernel changes. For files outside the
accelerator directory, add them to Vivado in Tcl and pass them to Make
with `RM_EXTRA_DEPS` so edits trigger a rebuild.

## Match the host and rebuild

Use the assigned bases and register offsets in the matching C host. In the
timer example these are `TIMER_BASE_ADDR` at `0x42000000` and
`BRAM_BASE_ADDR` at `0x80000000`. If you move a segment, update the
corresponding base in C. If you replace the timer with a different
peripheral, also update the offsets and how the host starts and checks
the operation. For HLS, use the exported register header and check that
your DDR buffers fit and do not overlap.

The timer starter's address assignment in Tcl shows the control
segment and the size of its window. An export will update this line
when you move the timer in Address Editor.

```tcl
assign_bd_address -offset 0x42000000 -range 0x00010000 \
    -target_address_space [get_bd_addr_spaces S00_AXI_0] \
    [get_bd_addr_segs axi_timer_0/S_AXI/Reg] -force
```

Rebuild from the repository root and check the implementation timing
summary before running the host with the new partial. Use the same
shell revision and `FREQ` as the image programmed on the board.

```sh
make hw FREQ=200 ACCEL=my_timer
make sw ACCEL=my_timer
sudo ./sw/my_timer build/200mhz/my_timer/bin/top_A1_reconfig.bin
```

See the [software guide](../../sw/README.md) for the host API.
