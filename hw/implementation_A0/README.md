# Static shell implementation

The repository includes the 100, 200 and 250 MHz shells under
`top_static/<frequency>mhz/`. If you build with `FREQ=200`, Make uses
`top_static/200mhz/top_A0_locked.dcp` automatically.

| File in each frequency directory | Use |
| --- | --- |
| `top_A0_locked.dcp` | Locked static checkpoint used when implementing an A1 accelerator |
| `top_A0.bit` | Full image for Vivado Hardware Manager |
| `static_au250.mcs.gz` | Compressed flash programming image |
| `timer_bram/top_A1_reconfig.bin` and `ddr_scale_hls/top_A1_reconfig.bin` | Ready-to-run example partials |

Use the full image and partials from the same shell revision. When changing
the shell, rebuild your accelerator against the new checkpoint. The
`release.json` and `SHA256SUMS` in each directory identify the artifacts.
New accelerators normally reuse these files. Rebuild the static shell
when changing platform infrastructure, and check the A1 interface,
address map and host assumptions together.

For persistent provisioning, extract the MCS and follow the site's U250
flash procedure. The command below writes the 200 MHz image to the current
directory.

```sh
gzip -dc hw/implementation_A0/top_static/200mhz/static_au250.mcs.gz > static_au250.mcs
```

For development against another shell location, set `SHELL_ROOT` to the
directory containing the frequency folders. For full PR verification, pass
the matching routed checkpoint separately as `A0_REFERENCE` to `make verify`.
