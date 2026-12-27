///|
fn measured_node(tracker : @lifetime.Tracker) -> @tree.LayoutNode {
  let token = tracker.capture()
  @tree.LayoutNode::with_measure("measured", @style.Style::default(), {
    func: fn(_, _) {
      token.touch()
      { min_width: 10.0, max_width: 10.0, min_height: 10.0, max_height: 10.0, }
    },
  })
}

///|
fn drop_node(tracker : @lifetime.Tracker) -> Unit {
  let node = measured_node(tracker)
  ignore(node.uid)
}

///|
fn drop_tree(tracker : @lifetime.Tracker) -> Unit {
  let tree = @tree.LayoutTree::new(measured_node(tracker), 100.0, 100.0)
  ignore(tree.root.uid)
}

///|
fn main {
  let bare = @lifetime.Tracker::new()
  for _ in 0..<100 {
    drop_node(bare)
  }
  println("captures after dropping bare LayoutNodes: \{bare.count()}")
  let wrapped = @lifetime.Tracker::new()
  for _ in 0..<100 {
    drop_tree(wrapped)
  }
  println("captures after dropping LayoutTrees: \{wrapped.count()}")
}
