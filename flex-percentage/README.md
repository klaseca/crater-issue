# Percentage max sizes use the outer flex cross size

A centered child with a preferred size of 18 × 18 and a percentage maximum
can overlap its parent's padding. In a row this affects max-height. In a
column this affects max-width. Both axes have definite sizes in these examples.

## Run

From the repository root, run the two standalone implementations.

```sh
moon -C flex-percentage run src --target native --release
cargo run --manifest-path flex-percentage/taffy/Cargo.toml --locked --quiet
```

[MoonBit source](src/main.mbt) calls Crater's immutable node API.
[Rust source](taffy/src/main.rs) uses TaffyTree with rounding disabled.
Neither program uses Skerry. The Rust comparison is optional.

## Reproduction

The outer flex container allocates the parent's cross size along its own
main axis. The parent uses border-box sizing, equal padding on all sides,
and centered alignment. The child has no padding or border. Its minimum
size and flex shrink are zero.

In the padded row, the parent is 16 high with padding 3 on each side.
The expected maximum height is 10. Crater returns height 16 at y = 0.
Taffy returns height 10 at y = 3. Swap axes for the column.

Each program prints the allocated parent size, content size, expected child
size, actual child size and child offset along the cross axis. The expected
size is the smaller of 18 and the requested fraction of the content size.

## Observations

Crater 0.19.1 and 0.19.3 produced identical results. The table applies to
both directions. The last two columns show size and offset.

| Case | Parent | Padding per side | Maximum | Crater | Taffy 0.16.1 |
| --- | ---: | ---: | ---: | ---: | ---: |
| plain | 12 | 0 | 100% | 12 / 0 | 12 / 0 |
| padded | 16 | 3 | 100% | 16 / 0 | 10 / 3 |
| half | 24 | 4 | 50% | 12 / 6 | 8 / 8 |
| max, capped from 40 | 16 | 3 | 100% | 16 / 0 | 10 / 3 |
| shrink, reduced from 40 | 12 | 3 | 100% | 12 / 0 | 6 / 3 |
| min, raised from 8 | 32 | 3 | 100% | 18 / 7 | 18 / 7 |
| click, capped from 40 | 10 | 2 | 100% | 10 / 0 | 6 / 2 |
| zero content | 6 | 3 | 100% | 6 / 0 | 0 / 3 |

## Candidate fix

In `layout/flex/flex.mbt`, the cross-axis maximum calculation adds padding
and border back to the row's inner height and uses the column's outer width.
Taffy resolves the maximum against the definite inner size in
`src/compute/flexbox.rs`.

The [diagnostic patch](cross-axis.patch) uses the already computed inner
dimensions for these two percentage branches. With the patch on an isolated
copy of crater-layout 0.19.3, all 16 results matched Taffy and all 443 native
tests in the local layout test workspace passed. The patch is included for
inspection and is never applied by the example. It targets the Crater repository
layout, with paths relative to its root.

The scope here is percentage maxima in single-line flex containers. The
experiment does not cover percentage minima, calc expressions, wrapping,
indefinite cross sizes or the browser integration suite.
