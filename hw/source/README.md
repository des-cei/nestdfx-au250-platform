# Source files

This folder contains the fixed source files used by the reconfigurable hardware flow.

The most important file is:

```text
hdl/reconfig_base_inst.vhd
```

This VHDL file is the fixed shell-facing wrapper for the A1 reconfigurable region. It defines the interface expected by the static shell.

## How it is used

Each accelerator creates its own internal Vivado block design through:

```text
accelerators/<ACCEL>/project_gen_reconfig.tcl
```

That block design is generated as:

```text
reconfig_base_inst_bd_wrapper
```

and is instantiated under the fixed wrapper:

```text
reconfig_base_inst
└── reconfig_base_inst_bd_wrapper
```

So the accelerator-specific logic goes inside the block design, while the shell-facing wrapper remains stable.

## Constraints

[`xdc/top.xdc`](xdc/top.xdc) is the retained platform reference. The
application build inherits the shell constraints from its locked DCP.
Keep new RM constraints beside the accelerator Tcl and add them to
`constrs_1` from that script.

## Working on an accelerator

Keep the fixed VHDL interface compatible with the shell. Put your RTL,
constraints and packaged IP under the
[accelerator folder](../accelerators/README.md). A deliberate change to
the shell-facing ports needs a matching static shell and checkpoint.
Check the host software too if the address map or interrupt wiring changes.
