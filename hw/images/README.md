# Block diagrams and address maps

## Static shell

![Original Vivado static shell block diagram](shell_block_diagram.png)

This is the original shell diagram. The current shell has separate
clock outputs for A1 (100, 200 or 250 MHz), HBICAP (100 MHz) and CMS
(50 MHz), with AXI clock converters on the HBICAP and CMS paths. Follow
the XDMA connections in the diagram to see how the shutdown managers
sit between the static logic and the replaceable A1 module.

**TODO:** Replace the original figure with the current clock-split design.

![Vivado static shell address map](shell_address_map.png)

The static address windows shown here still apply. AXI-Lite control and
full AXI data use separate address spaces.

| Path | Base | Window | What it reaches |
| --- | --- | --- | --- |
| AXI-Lite to A1 control | `0x42000000` | 32 MiB | Accelerator registers through `S00_AXI_0` |
| Full AXI to A1 memory | `0x80000000` | 32 MiB | Memory inside A1 through `S00_AXI_1` |
| Full AXI to DDR | `0x00000000` | 1 GiB | External DDR, reachable from host DMA and A1's `M00_AXI_0` |
| AXI-Lite to CMS | `0x41000000` | 256 KiB | Card management and telemetry registers |
| AXI-Lite to HBICAP control | `0x41040000` | 64 KiB | Reconfiguration control and status registers |
| Full AXI to HBICAP data | `0x40000000` | 128 MiB | Window used by the host to stream the partial bitstream |

## Example mappings inside A1

![Timer and BRAM block diagram](reconfig_region_block_diagram.png)

![Timer and BRAM address map](reconfig_region_address_map.png)

The shell reserves the windows above. Each accelerator assigns its own
segments within them. The timer example uses 64 KiB at `0x42000000` for
registers and 1 MiB at `0x80000000` for BRAM. The DDR scaler uses the
same control base and reaches external DDR through its A1 master.

If you move a peripheral, check the new address in Vivado's Address
Editor and update the matching host code. Check the [A1 port widths](../README.md#hardware-contract)
and the [accelerator Tcl](../accelerators/README.md) when adapting a design.
