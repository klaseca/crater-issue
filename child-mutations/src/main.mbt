///|
fn main {
  let style = @style.Style::default()
  let old = @tree.LayoutNode::new("old", style, [])
  let root = @tree.LayoutNode::new("root", style, [old])
  let tree = @tree.LayoutTree::new(root, 200.0, 100.0)
  println("old indexed before removal: \{tree.find_node(old.uid) is Some(_)}")
  ignore(root.remove_child_at(0))
  let fresh = @tree.LayoutNode::new("fresh", style, [])
  ignore(root.insert_child(fresh, 0))
  println("first child: \{root.children[0].id}")
  println("old indexed after removal: \{tree.find_node(old.uid) is Some(_)}")
  println("old has parent: \{tree.get_parent(old.uid) is Some(_)}")
  println("fresh indexed: \{tree.find_node(fresh.uid) is Some(_)}")
  println("fresh has parent: \{tree.get_parent(fresh.uid) is Some(_)}")
}
