# Percentage height drops the content contribution to an auto-height flex parent

Changing a child's height from `auto` to `100%` collapses a flex parent from
40 to 0 even though the child still contains a fixed-height 40px box.
Both row and column parents reproduce it. No padding, text measurement,
percentage maxima or flex shrinking are involved.

## Run

From the repository root, run the [MoonBit example](src/main.mbt) and
optionally the [Taffy comparison](taffy/src/main.rs).

```sh
moon -C intrinsic-percentage-height run src --target native --release
cargo run --manifest-path intrinsic-percentage-height/taffy/Cargo.toml --locked --quiet
```

The root is a 200 × 200 column. Its child is a 100px wide flex container
with automatic height. The percentage-height item inside that container
has a single 40 × 40 child. The optional sibling is 60px tall.
Items are centered on the cross axis and have explicit zero minima.

## Results

Each pair is the parent height followed by the percentage item's height.
The programs also print 50% and 150% cases. Nine of the 16 cases differ.

| Parent | Sibling | Item height | Crater 0.19.3 | Taffy 0.16.1 |
| --- | --- | --- | --- | --- |
| Row or column | No | auto | 40 / 40 | 40 / 40 |
| Row or column | No | 50% | 0 / 0 | 40 / 20 |
| Row or column | No | 100% | 0 / 0 | 40 / 40 |
| Column | Yes | 50% | 60 / 30 | 100 / 50 |
| Column | Yes | 100% | 60 / 60 | 100 / 100 |
| Row | Yes | 100% | 60 / 60 | 60 / 60 |

With the sibling, the column only counts the sibling's height. In a row,
the taller sibling masks the missing contribution. Taffy uses the content
when sizing the parent, then resolves the percentage against that height.

## Question

In `layout/flex/flex.mbt`, some intrinsic height calculations count only
vertical margins for a percentage-height child, while the auto branch
measures its content. Could unresolved percentage heights use the content
contribution during intrinsic sizing and keep the percentage for final layout?
