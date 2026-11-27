# Reconfigurable hardware

The Alveo U250 static shell contains PCIe/XDMA, DDR4, HBICAP and CMS. Each
accelerator supplies the reconfigurable module (RM) for A1. The
[locked static checkpoint](implementation_A0/README.md) is included in the
repository for each supported clock.

## Repository layout

- [Accelerators](accelerators/README.md) contains the timer/BRAM and DDR scale examples.
- [DFX project](dfx_prj/README.md) explains how to generate and edit the Vivado project.
- [Scripts](scripts/README.md) contains the shared Vivado stages.
- [Sources](source/README.md) contains the fixed VHDL wrapper.
- [Images](images/README.md) shows the shell, example block designs and address maps.

## Build the timer example

From the repository root, run `make hw FREQ=200 ACCEL=timer_bram`.
Make runs the following stages. To stop at a particular stage, run
`make -C hw <target> FREQ=200 ACCEL=timer_bram`.

| Target | Output under `build/200mhz/timer_bram/` |
| --- | --- |
| `vivado_dfx_proj` | `dfx_prj/reconfig_prj/reconfig.xpr` |
| `out_of_context_syn` | `synthesis/reconfig.dcp` |
| `implementation_A1` | `implementation_A1/A1/top_A1_locked.dcp` and `implementation_A1/A1/reports/timing_summary.rpt` |
| `generate_bit` | `bitstreams/A1_level1/top_A1_reconfig.bit` and `bin/top_A1_reconfig.bin` |

Make picks the locked checkpoint by frequency when it implements A1.
Review the timing summary before using a partial. `make verify` from the
repository root writes timing, clock and CDC reports under the selected
build's `reports/`. A maintainer can pass `A0_REFERENCE` to also verify
the configuration against the matching routed A0 reference.

## Hardware contract

The [VHDL wrapper](source/hdl/reconfig_base_inst.vhd) defines the A1 boundary.

| A1 interface | Data width | Use |
| --- | --- | --- |
| `S00_AXI_0` | 32-bit AXI-Lite | Host access to accelerator registers |
| `S00_AXI_1` | 32-bit AXI4 | Host DMA into A1, for example to BRAM |
| `M00_AXI_0` | 512-bit AXI4 | Accelerator access to the static data fabric, including DDR |

All three interfaces have 32-bit addresses. A1 receives a clock and
an active-low reset, and exposes four interrupt lines. Keep the boundary fixed
and adapt the logic and [host application](../sw/README.md) inside that
contract.
