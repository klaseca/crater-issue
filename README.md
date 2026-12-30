# Crater layout examples

Seven independent MoonBit examples for `mizchi/crater-layout@0.19.3`.
Each directory contains a module in the shared workspace, source code, observations
and a question for the maintainers. No UI framework or window is required.

| Example | What it checks |
| --- | --- |
| [Native lifetime](layout-tree-cycle/README.md) | Counts live measurement captures after dropping nodes and trees |
| [Child mutations](child-mutations/README.md) | Compares child lists with UID and parent lookups after replacement |
| [Constrained measurement](constrained-measurement/README.md) | Traces the widths passed to a measured leaf during flex shrink |
| [Flex percentage limits](flex-percentage/README.md) | Compares percentage maxima against Taffy in padded rows and columns |
| [Intrinsic percentage height](intrinsic-percentage-height/README.md) | Shows a percentage-height child losing its content contribution to an auto-height flex parent |
| [Incremental rebuild](incremental-rebuild/README.md) | Times node conversion and single-child edits across three tree sizes |
| [Tree adapter](tree-adapter/README.md) | Demonstrates explicit synchronization with a host-owned tree |

## Run from the repository root

Install MoonBit and a native C toolchain. Run any example independently.

```sh
moon -C layout-tree-cycle run src --target native --release
moon -C child-mutations run src --target native --release
moon -C constrained-measurement run src --target native --release
moon -C flex-percentage run src --target native --release
moon -C intrinsic-percentage-height run src --target native --release
moon -C incremental-rebuild run src --target native --release
moon -C tree-adapter run src --target native --release
```

The programs print observations. Compare them with the corresponding README.
A successful exit means the example ran, even when it reproduced a defect.
Timings are machine-dependent.
