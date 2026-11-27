# Developer Notes

This file collects implementation details, assumptions, known gotchas and
recommended fixes for maintainers of this template.

## Reconfiguration flow (static / A1)

- `alveo_reconfigure()` implements the static/A1-region flow used by this
  template. It asserts a small set of shell-to-A1 gate registers, programs
  HBICAP control words, streams the `.bin` into the HBICAP data address via
  the dedicated XDMA reconfiguration device, polls for completion, and then
  releases the gates.
- Gate addresses are defined in `alveo.h` (`ALVEO_DFX_SHUTDOWN_*` and
  `ALVEO_DFX_DECOUPLER_0_ADDR`). These registers are part of the stable
  address map implemented by the static shell.

## HBICAP control mapping and `mmap()` alignment

- Current implementation maps a fixed `0x10000` control window at the
  `ALVEO_HBICAP_CTRL_ADDR` user offset and indexes words by fixed offsets.
  This works when the control base and offsets are page-aligned (current
  constants are page-aligned).
- Recommended robustness improvement: align the `mmap()` offset to the system
  page boundary and compute a pointer delta for non-page-aligned control bases.
  This avoids assumptions about control-base alignment if constants change.

Suggested mapping pattern (conceptual):

```c
long page = sysconf(_SC_PAGESIZE);
uint64_t user_offset = ALVEO_AXIL_USER_OFFSET(ALVEO_HBICAP_CTRL_ADDR);
uint64_t map_off = user_offset & ~(page - 1);
uint64_t delta = user_offset - map_off; /* pointer delta into mapped region */
void *map = mmap(NULL, map_size + delta, PROT_READ|PROT_WRITE, MAP_SHARED, fd, (off_t)map_off);
volatile uint32_t *hbicap = (volatile uint32_t *)((unsigned char *)map + delta);
```

Notes:
- Use `map_size + delta` for the `mmap()` length to ensure the control range is fully mapped.
- Unmap using the original mapping pointer and total mapped size.

## XDMA transfer behavior

- `xdma_transfer()` uses repeated `read()`/`write()` calls limited by
  `ALVEO_RW_MAX_SIZE` and checks for short transfers and zero-length EOFs.
  If you observe short transfers, inspect kernel logs and device permissions
  first. Short transfers may indicate driver/firmware issues or resource
  constraints on the host.

## `posix_memalign`

The Makefile enables POSIX declarations using `-D_POSIX_C_SOURCE=200809L`.
Keep that definition when overriding `CPPFLAGS` for a host that calls
`posix_memalign()`.

## Error reporting and errno policy

- The helper `report_errno()` in `alveo.c` returns negative errno-style
  values and prints a short message to `stderr`. This is a simple and
  consistent policy for a small template but consider returning richer error
  contexts or logging to a structured log for larger projects.

## Tests and CI

- Recommended: add a CI job that runs `make sw ACCEL=<name>` for host build checks and `make hw` with an
  matching repository shell for gateware checks.
- If you can include a licensable test bitstream, add a small runtime test
  that runs an example host on a board provisioned with the matching shell in CI. If you
  cannot include a bitstream in the repo, provide a small test that checks
  compile and static analysis only.

## Hardware files

- [Fixed A1 wrapper](../hw/source/hdl/reconfig_base_inst.vhd)
- [Hardware build scripts](../hw/scripts/README.md)
- [Accelerator and host tutorial](../hw/accelerators/README.md)
