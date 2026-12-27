///|
struct Item {
  id : String
  mut height : Double
  children : Array[Item]
}

///|
fn project(item : Item, count : Ref[Int32]) -> @tree.LayoutNode {
  count.val += 1
  let node = @tree.LayoutNode::new(
    item.id,
    @style.Style::default(),
    item.children.map(child => project(child, count)),
  )
  if item.children.is_empty() {
    node.set_height(item.height)
  } else {
    node.set_display(Flex).set_flex_direction(Column)
  }
}

///|
fn main {
  @dispatch.setup()
  let ui = Item::{
    id: "list",
    height: 0.0,
    children: Array::makei(100, i => Item::{
      id: "row-\{i}",
      height: 10.0,
      children: [],
    }),
  }
  let count = Ref(0)
  let projection = project(ui, count)
  let layout = @tree.LayoutTree::new(projection, 200.0, 2000.0)
  println("projected nodes=\{count.val}")
  println("initial y=\{layout.compute_incremental().children[1].y}")
  ui.children[0].height = 20.0
  println("after host edit y=\{layout.compute_incremental().children[1].y}")
  ignore(projection.children[0].set_height(ui.children[0].height))
  println("after explicit sync y=\{layout.compute_incremental().children[1].y}")
}
