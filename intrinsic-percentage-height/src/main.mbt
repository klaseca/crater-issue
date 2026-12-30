///|
fn run(row : Bool, sibling : Bool, height : @values.Dimension) -> Unit {
  @layout.reset_intrinsic_cache()
  @block.clear_block_intrinsic_caches()
  let base = {
    ..@style.Style::default(),
    display: Flex,
    box_sizing: BorderBox,
    flex_direction: if row {
      Row
    } else {
      Column
    },
    align_items: Center,
    flex_shrink: 0.0,
    min_width: Length(0.0),
    min_height: Length(0.0),
    width: Length(40.0),
    height: Length(40.0),
  }
  let content = @node.Node::new("content", base, [])
  let child = @node.Node::new("child", { ..base, height, }, [content])
  let children = [child]
  if sibling {
    children.push(
      @node.Node::new("sibling", { ..base, height: Length(60.0), }, []),
    )
  }
  let parent = @node.Node::new(
    "parent",
    { ..base, width: Length(100.0), height: Auto, },
    children,
  )
  let root = @node.Node::new(
    "root",
    {
      ..base,
      flex_direction: Column,
      width: Length(200.0),
      height: Length(200.0),
    },
    [parent],
  )
  let p = @layout.compute_layout_in_context(root, {
      available_width: 200.0,
      available_height: Some(200.0),
      sizing_mode: Definite,
      viewport_width: 200.0,
      viewport_height: 200.0,
      stretch_width: false,
      stretch_height: false,
    }).children[0]
  let axis = if row { "row" } else { "column" }
  let value = match height {
    Percent(f) => "\{f * 100.0}%"
    _ => "auto"
  }
  println("\{axis} \{sibling} \{value} \{p.height} \{p.children[0].height}")
}

///|
fn main {
  println("direction sibling height parent child")
  let heights : Array[@values.Dimension] = [
    Auto,
    Percent(0.5),
    Percent(1.0),
    Percent(1.5),
  ]
  for row in [false, true] {
    for sibling in [false, true] {
      for height in heights {
        run(row, sibling, height)
      }
    }
  }
}
