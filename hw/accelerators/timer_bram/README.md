# `timer_bram` accelerator example

This is the basic reference reconfigurable module for the A1 region.

It contains a simple design with:

- AXI Timer on the AXI-Lite control path.
- AXI BRAM Controller on the full-AXI data path.

It is useful as a first sanity check because it validates the main runtime paths used by the shell:

- HBICAP partial reconfiguration.
- AXI-Lite register access through XDMA.
- Full-AXI XDMA write/read transfers.

## Files

- `project_gen_reconfig.tcl`: Vivado project-generation script for this accelerator.

## Build and run

From the repository root, with the [matching shell on the board](../../../README.md#quick-start) for the last step.

```sh
make hw ACCEL=timer_bram FREQ=200
make sw ACCEL=timer_bram
sudo ./sw/timer_bram build/200mhz/timer_bram/bin/top_A1_reconfig.bin
```

The timer uses AXI-Lite base `0x42000000`, and the BRAM is visible to
XDMA at `0x80000000`.

The [timer/BRAM diagram and address
map](../../images/README.md#example-mappings-inside-a1) show how the timer, BRAM
and traffic generator connect. The host checks that the timer advances and that the
XDMA readback matches the pattern written to BRAM.
