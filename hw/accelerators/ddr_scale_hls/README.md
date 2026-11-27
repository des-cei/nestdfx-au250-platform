# `ddr_scale_hls` accelerator example

This is an HLS-based reconfigurable module for the A1 region.

The accelerator implements a simple DDR scaler. The host writes input data to DDR through XDMA, the HLS accelerator reads it through its `m_axi` interface, scales the data, writes the result back to DDR, and the host reads the output through XDMA.

## Architecture

```text
Host
↓ XDMA
DDR
↓
HLS Accelerator inside A1
├─ AXI-Lite control
└─ m_axi DDR master
↓
DDR
↓ XDMA
Host
```

## Files

- `project_gen_reconfig.tcl`: Vivado project-generation script for this accelerator.
- `hls/`: HLS source, testbench, scripts and exported IP.

## HLS IP catalog

This accelerator uses an HLS-generated IP. The exported HLS IP must be added to the Vivado IP catalog inside `project_gen_reconfig.tcl` before the block design checks or IP instantiation steps.

The project-generation script should include the HLS export directory as an IP repository, for example:

```tcl
set_property ip_repo_paths [list [file normalize "$script_folder/hls/export"]] [current_project]
update_ip_catalog
```

Adjust the path if the exported IP is stored somewhere else.

Without adding the HLS IP repository to the catalog, Vivado will not be able to instantiate the accelerator IP in the generated block design.

## Build and run

From the repository root, with the [matching shell on the board](../../../README.md#quick-start) for the last step.

```sh
make hw ACCEL=ddr_scale_hls FREQ=200
make sw ACCEL=ddr_scale_hls
sudo ./sw/ddr_scale_hls build/200mhz/ddr_scale_hls/bin/top_A1_reconfig.bin 7 1024
```

The checkout includes exported IP so the normal RM build needs only Vivado.
After changing the HLS source, use `make -C hw/accelerators/ddr_scale_hls/hls`
to compile the C++ testbench and run that directory's `ddr_scale_tb`.
Use `make clean` in that directory to remove the testbench binary.
From a scratch copy of `hls/`, run `vitis_hls -f run_hls.tcl` to simulate, synthesize and
export an IP catalog package. The script defaults to a 5 ns HLS target.
Extract the generated IP ZIP from `ddr_scale_accel_hls/sol1/impl/ip/` into
a fresh `export/` directory in the accelerator source tree so
`export/component.xml` describes the new
version. Keep its VLNV compatible with the project Tcl or update the Tcl
to use the new VLNV. Rebuild and check timing with the intended shell.

The [example address map](../../images/README.md#example-mappings-inside-a1) shows
how the HLS control window and DDR master fit the shell. The host exercises DDR
through XDMA and compares the output buffer with the expected scaled values.
If you use this example for a different HLS kernel, match the C host's
`HLS_CTRL_BASE_ADDR` to the block design and its control offsets to the
new IP's exported register header. Update `INPUT_DDR_ADDR` and
`OUTPUT_DDR_ADDR` if you change the DDR buffer layout.
