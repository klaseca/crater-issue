use taffy::prelude::*;

fn run(row: bool, sibling: bool, pct: Option<f32>) {
    let mut t: TaffyTree<()> = TaffyTree::new();
    t.disable_rounding();
    let base = Style {
        display: Display::Flex,
        box_sizing: BoxSizing::BorderBox,
        flex_direction: if row {
            FlexDirection::Row
        } else {
            FlexDirection::Column
        },
        align_items: AlignItems::CENTER,
        flex_shrink: 0.,
        min_size: Size {
            width: length(0.),
            height: length(0.),
        },
        size: Size {
            width: length(40.),
            height: length(40.),
        },
        ..Default::default()
    };
    let content = t.new_leaf(base.clone()).unwrap();
    let child = t
        .new_with_children(
            Style {
                size: Size {
                    width: length(40.),
                    height: pct.map(percent).unwrap_or_else(auto),
                },
                ..base.clone()
            },
            &[content],
        )
        .unwrap();
    let mut children = vec![child];
    if sibling {
        children.push(
            t.new_leaf(Style {
                size: Size {
                    width: length(40.),
                    height: length(60.),
                },
                ..base.clone()
            })
            .unwrap(),
        );
    }
    let parent = t
        .new_with_children(
            Style {
                size: Size {
                    width: length(100.),
                    height: auto(),
                },
                ..base.clone()
            },
            &children,
        )
        .unwrap();
    let root = t
        .new_with_children(
            Style {
                size: Size {
                    width: length(200.),
                    height: length(200.),
                },
                flex_direction: FlexDirection::Column,
                ..base
            },
            &[parent],
        )
        .unwrap();
    t.compute_layout(
        root,
        Size {
            width: AvailableSpace::Definite(200.),
            height: AvailableSpace::Definite(200.),
        },
    )
    .unwrap();
    let axis = if row { "row" } else { "column" };
    let value = pct
        .map(|f| format!("{}%", f * 100.))
        .unwrap_or("auto".into());
    println!(
        "{axis} {sibling} {value} {} {}",
        t.layout(parent).unwrap().size.height,
        t.layout(child).unwrap().size.height
    );
}

fn main() {
    println!("direction sibling height parent child");
    for row in [false, true] {
        for sibling in [false, true] {
            for pct in [None, Some(0.5), Some(1.), Some(1.5)] {
                run(row, sibling, pct);
            }
        }
    }
}
