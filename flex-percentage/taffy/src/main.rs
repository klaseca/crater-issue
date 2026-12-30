use taffy::prelude::*;

fn run(
    row: bool,
    name: &str,
    outer: f32,
    base: f32,
    lower: f32,
    upper: f32,
    pad: f32,
    fraction: f32,
) {
    let mut tree: TaffyTree<()> = TaffyTree::new();
    tree.disable_rounding();
    let common = Style {
        display: Display::Flex,
        box_sizing: BoxSizing::BorderBox,
        align_items: AlignItems::CENTER,
        min_size: Size {
            width: length(0.),
            height: length(0.),
        },
        ..Default::default()
    };
    let minimum = name == "minimum";
    let child = tree
        .new_leaf(Style {
            size: Size {
                width: length(18.),
                height: length(18.),
            },
            min_size: if minimum {
                Size {
                    width: percent(fraction),
                    height: percent(fraction),
                }
            } else {
                common.min_size
            },
            max_size: if minimum {
                common.max_size
            } else {
                Size {
                    width: percent(fraction),
                    height: percent(fraction),
                }
            },
            flex_shrink: 0.,
            ..common.clone()
        })
        .unwrap();
    let dimensions = |main: f32, cross: f32| Size {
        width: if row { main } else { cross },
        height: if row { cross } else { main },
    };
    let parent = tree
        .new_with_children(
            Style {
                flex_direction: if row {
                    FlexDirection::Row
                } else {
                    FlexDirection::Column
                },
                flex_shrink: 1.,
                size: dimensions(60., base).map(length),
                min_size: dimensions(0., lower).map(length),
                max_size: dimensions(100., upper).map(length),
                padding: Rect {
                    left: length(pad),
                    right: length(pad),
                    top: length(pad),
                    bottom: length(pad),
                },
                ..common.clone()
            },
            &[child],
        )
        .unwrap();
    let root = tree
        .new_with_children(
            Style {
                flex_direction: if row {
                    FlexDirection::Column
                } else {
                    FlexDirection::Row
                },
                size: dimensions(60., outer).map(length),
                ..common
            },
            &[parent],
        )
        .unwrap();
    tree.compute_layout(
        root,
        Size {
            width: AvailableSpace::Definite(if row { 60. } else { outer }),
            height: AvailableSpace::Definite(if row { outer } else { 60. }),
        },
    )
    .unwrap();
    let p = tree.layout(parent).unwrap();
    let c = tree.layout(child).unwrap();
    let (axis, size, actual, offset) = if row {
        ("row", p.size.height, c.size.height, c.location.y)
    } else {
        ("column", p.size.width, c.size.width, c.location.x)
    };
    let inner = size - 2. * pad;
    let expected = if minimum {
        18_f32.max(inner * fraction)
    } else {
        18_f32.min(inner * fraction)
    };
    println!("{axis} {name} {size} {inner} {expected} {actual} {offset}");
}

fn main() {
    println!("axis case parent content expected child offset");
    for row in [true, false] {
        run(row, "minimum", 80.0, 48.0, 0.0, 100.0, 4.0, 0.5);
        run(row, "plain", 60.0, 12.0, 0.0, 100.0, 0.0, 1.0);
        run(row, "padded", 60.0, 16.0, 0.0, 100.0, 3.0, 1.0);
        run(row, "half", 60.0, 24.0, 0.0, 100.0, 4.0, 0.5);
        run(row, "max", 60.0, 40.0, 0.0, 16.0, 3.0, 1.0);
        run(row, "shrink", 12.0, 40.0, 0.0, 100.0, 3.0, 1.0);
        run(row, "min", 60.0, 8.0, 32.0, 100.0, 3.0, 1.0);
        run(row, "click", 60.0, 40.0, 0.0, 10.0, 2.0, 1.0);
        run(row, "zero", 60.0, 6.0, 0.0, 100.0, 3.0, 1.0);
    }
}
