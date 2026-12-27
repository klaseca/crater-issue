///|
fn run(width : Double) -> Unit {
  let style = @style.Style::default()
  let leaf = @tree.LayoutNode::with_measure("label", style, {
    func: fn(w, h) {
      println("measure(\{w}, \{h})")
      let height = if w > 0.0 && w < 100.0 { 20.0 } else { 10.0 }
      {
        min_width: 50.0,
        max_width: 100.0,
        min_height: height,
        max_height: height,
      }
    },
  }).set_flex_shrink(1.0)
  let icon = @tree.LayoutNode::new("icon", @style.Style::default(), [])
    .set_width(45.0)
    .set_height(10.0)
    .set_flex_shrink(0.0)
  let root = @tree.LayoutNode::new("row", @style.Style::default(), [leaf, icon])
    .set_display(Flex)
    .set_flex_direction(Row)
    .set_width(width)
    .set_align_items(Start)
  println("row width=\{width}")
  let result = @tree.LayoutTree::new(root, width, 100.0).compute_full().children[0]
  println("label width=\{result.width} height=\{result.height}")
}

///|
fn main {
  @dispatch.setup()
  run(160.0)
  run(120.0)
}
