# Could Crater accept a host-owned tree for layout?

API discussion. A retained UI already stores node identity, child order and
style inputs. This example projects a small host tree into Crater, then
shows the synchronization required for one edit.

## Reproduce

From the directory containing this README, run

```sh
moon run src --target native --release
```

Tested on Windows x64 with moon 0.1.20261218, moonc v1.0.0-rc3+59b6157b9,
`mizchi/crater-layout@0.19.3` and `mizchi/css@0.8.2`. No dependency patches.
See [the example](src/main.mbt) and run `moon tree` to check resolved versions.

## Observed

```text
projected nodes=101
initial y=10
after host edit y=10
after explicit sync y=20
```

The example copies a column and 100 leaves once. It edits the first host
leaf, then explicitly updates the corresponding Crater node. The second
row moves correctly after synchronization. This is expected for independent
objects. No automatic observation of host mutations is assumed.

## Question

Is there an existing extension point for a host to expose child IDs,
style inputs and measurements directly while retaining Crater's algorithms?
The host could signal dirty IDs explicitly and keep layout results or
per-node caches in its own storage.

An adapter would avoid maintaining two sets of child relationships in
dynamic lists. A supported pattern for synchronizing a persistent LayoutTree
would also help if direct traversal is outside the project's scope.
