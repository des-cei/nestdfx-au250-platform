# Vivado scripts

The hardware Makefile calls the shared scripts below. Each accelerator's
project-generation Tcl lives under [accelerators](../accelerators/README.md).

| Script | Working directory in the build | Output |
| --- | --- | --- |
| [`syn_reconfig.tcl`](syn_reconfig.tcl) | `synthesis/` | Synthesized RM checkpoint `reconfig.dcp` |
| [`implement_A1_level1.tcl`](implement_A1_level1.tcl) | `implementation_A1/` | Routed `A1/top_A1_locked.dcp` and timing and utilization reports |
| [`generate_all_bitstreams.tcl`](generate_all_bitstreams.tcl) | `bitstreams/` | A1 partial BIT and `../bin/top_A1_reconfig.bin` |

Run the stages through Make from the repository root.

```sh
make -C hw out_of_context_syn FREQ=200 ACCEL=timer_bram
make -C hw implementation_A1 FREQ=200 ACCEL=timer_bram
make -C hw generate_bit FREQ=200 ACCEL=timer_bram
```

Make runs any prerequisite stages that need rebuilding. The implementation
script combines the synthesized RM with the selected locked checkpoint.
Inspect `implementation_A1/A1/reports/timing_summary.rpt` in the build
directory before using the partial. The adjacent `utilization.rpt`
shows resource use. To inspect the routed design in the GUI, open its
checkpoint from the Vivado Tcl Console. This example uses the timer
build and assumes you launched Vivado from the repository root.

```tcl
open_checkpoint build/200mhz/timer_bram/implementation_A1/A1/top_A1_locked.dcp
```

Use the generated BIN with the HBICAP host loader. Keep accelerator
changes in the accelerator's Tcl and source files. Edits to the scripts
in this folder affect the shared flow.

To debug a stage directly in Vivado, run its Tcl from the working directory
in the table. Synthesis takes the IP job count, implementation takes the
absolute path to the locked seed, and bitstream generation takes no arguments.
