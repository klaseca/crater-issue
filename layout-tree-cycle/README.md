# Native LayoutTree retains measured nodes after the last tree reference is dropped

A measurement callback captures a token with a native finalizer. Wrapping the
node in a LayoutTree keeps the token alive even when the caller drops both
references. This happens before any layout computation or cache lookup.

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
captures after dropping bare LayoutNodes: 0
captures after dropping LayoutTrees: 100
```

Both loops return from a helper before reading the counter. The
[C sentinel](src/lifetime/lifetime.c) counts live tokens independently of
allocator or operating system memory statistics. Each token retains the
tracker. The tracker holds only a counter.

## Expected

Both counters should return to zero. A UI that repeatedly replaces layout
trees can otherwise retain resources captured by old measurement callbacks.

## Suspected cause

In `tree/layout_tree.mbt`, `LayoutTree::setup_dirty_callbacks` assigns a
closure capturing the tree to each node's `on_dirty` field. The tree owns
those nodes. Native reference counting cannot reclaim this cycle.

Could dirty propagation avoid retaining the tree, or could the API expose
a documented way to detach callbacks when a tree is retired?
