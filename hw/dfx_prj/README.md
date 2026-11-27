# Vivado DFX project generation

Make runs `hw/accelerators/<ACCEL>/project_gen_reconfig.tcl` for the
selected accelerator. The script recreates its block design, sets the
A1 clock from `FREQ` in MHz, and adds the fixed VHDL wrapper. It writes
the XPR that the next stage, out-of-context synthesis, opens. The
locked shell checkpoint is needed later, when implementing A1.

## Generate and open the project

Run these commands from the repository root.

```sh
make -C hw vivado_dfx_proj FREQ=200 ACCEL=timer_bram
vivado build/200mhz/timer_bram/dfx_prj/reconfig_prj/reconfig.xpr
```

Set `ACCEL=ddr_scale_hls` to generate the DDR example and open its own
XPR under `build/200mhz/ddr_scale_hls/`. If you set `BUILD_ROOT`, look
under that directory instead of `build/`.

## Edit and save the design

Open `reconfig_base_inst_bd` under **Sources → Design Sources**. The
**Address Editor** shows the accelerator's register and memory windows.
After editing the BD, validate and save it. Export it from the Vivado Tcl Console
to an existing directory.

```tcl
write_bd_tcl -force /path/to/scratch/exported_bd.tcl
```

Bring the changes back into your accelerator's `project_gen_reconfig.tcl`.
The generated project can be recreated by Make, so save the Tcl and any
new RTL, XDC or IP in the accelerator source folder. Run
`vivado_dfx_proj` again and check the regenerated block design before
proceeding to synthesis. See the
[accelerator guide](../accelerators/README.md#edit-the-block-design) for
the conventions the shared flow expects.
