# LayoutTree lookups become stale after removing and inserting children

After building a tree, replace its only child using `remove_child_at` and
`insert_child`. Query the same tree by both UIDs. No layout pass is required
to see the mismatch.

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
old indexed before removal: true
first child: fresh
old indexed after removal: true
old has parent: true
fresh indexed: false
fresh has parent: false
```

## Expected

The detached child should be absent from the tree and have no parent there.
The new child should be discoverable and its parent should be the root.

## Why this matters

A retained UI uses these lookups to update individual nodes. In
`tree/layout_tree.mbt`, construction builds the UID and parent maps.
The child mutators in `tree/yoga_api.mbt` change the children array and
mark the node dirty. The maps still describe the original structure.

Is mutation after construction supported? If so, could tree-level mutations
maintain the indexes and dirty propagation callbacks for attached and detached
subtrees? Otherwise, what is the supported way to update a live tree?
