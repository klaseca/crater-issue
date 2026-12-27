# Can incremental layout reuse immutable nodes for clean subtrees?

Performance question. A retained flex column changes only its first child's
height. The example measures the public node conversion separately from
incremental layout to show how each scales with sibling count.

## Reproduce

From the directory containing this README, run

```sh
moon run src --target native --release
```

Tested on Windows x64 with moon 0.1.20261218, moonc v1.0.0-rc3+59b6157b9,
`mizchi/crater-layout@0.19.3` and `mizchi/css@0.8.2`. No dependency patches.
See [the example](src/main.mbt) and run `moon tree` to check resolved versions.

## Procedure and sample results

Each size uses one tree. After warm-up, the first loop calls `root.to_node()`
100 times. The second loop alternates the first height between 11 and 10
for 100 incremental passes and reads the second child's y coordinate.

| Children | Conversion µs/op | Incremental µs/op | Hits / misses over 100 updates |
| ---: | ---: | ---: | ---: |
| 10 | 1.14 | 20.61 | 0 / 100 |
| 100 | 13.96 | 191.87 | 0 / 100 |
| 1000 | 132.92 | 2151.05 | 0 / 100 |

Expect `converted` to equal 100 × child count and `y_sum` to equal 1050.
Times vary by machine. These are separate loops. The conversion timing
cannot establish the exact fraction of time spent inside the solver.
The counters are Crater's reported stats, not a count of all visited nodes.

## Question

In `tree/incremental_compute.mbt`, a cache miss calls `node.to_node()`.
In `tree/layout_node.mbt`, this recursively maps all children. The solver
also synchronizes child caches after computing the result.

Could unchanged branches reuse their immutable representation? Moving later
siblings may still require placement work. The question concerns the cost
of reconstructing their inputs even when those inputs did not change.
