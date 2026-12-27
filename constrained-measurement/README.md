# Flex row estimates a measured leaf’s height after shrink without measuring its final width

A row contains a shrinkable label and a fixed 45 px sibling. The label
models two indivisible 50 px runs on 10 px lines. Its intrinsic widths are
50 and 100. At 75 px it needs two lines. The callback prints its inputs and
returns 20 px for a positive width below 100, otherwise 10 px.

## Reproduce

From the directory containing this README, run

```sh
moon run src --target native --release
```

Tested on Windows x64 with moon 0.1.20261218, moonc v1.0.0-rc3+59b6157b9,
`mizchi/crater-layout@0.19.3` and `mizchi/css@0.8.2`. No dependency patches.
See [the example](src/main.mbt) and run `moon tree` to check resolved versions.

## Observed

| Row width | Widths passed to measure in order | Final label width | Final height |
| --- | --- | --- | --- |
| 160 | 0, 100, 0, 0 | 100 | 10 |
| 120 | 0, 100, 0, 0, 0 | 75 | 13.333333333333334 |

All height arguments were zero. Each row uses fresh nodes and
`compute_full()`, with cross-axis alignment set to start.

## Expected for an externally measured label

The narrow label should occupy 20 px. Its measured height changes discretely
when a run wraps. The observed height matches proportional scaling
(10 × 100 / 75), which leaves too little room for the second line.

Is there a supported way to supply the height at the final content width
after flex shrink? If `MeasureFunc` only supplies intrinsic metrics, could
a constrained measurement hook handle this without a second host layout pass?
