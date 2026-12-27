///|
fn run(n : Int32) -> Unit {
  let style = @style.Style::default()
  let children = Array::makei(n, i => {
    @tree.LayoutNode::new("item-\{i}", @style.Style::default(), [])
    .set_height(10.0)
    .set_flex_shrink(0.0)
  })
  let root = @tree.LayoutNode::new("root", style, children)
    .set_display(Flex)
    .set_flex_direction(Column)
    .set_width(200.0)
  let tree = @tree.LayoutTree::new(root, 200.0, 20000.0)
  ignore(tree.compute_incremental())
  let stats = @tree.CacheStats::new()
  let iterations = 100
  let mut total = 0.0
  let mut converted = 0
  let start = @bench.monotonic_clock_start()
  for _ in 0..<iterations {
    let snapshot = root.to_node()
    converted += snapshot.children.length()
  }
  let conversion = @bench.monotonic_clock_end(start) / iterations.to_double()
  let start = @bench.monotonic_clock_start()
  for i in 0..<iterations {
    let h = if i % 2 == 0 { 11.0 } else { 10.0 }
    ignore(children[0].set_height(h))
    let layout = tree.compute_with_stats(stats)
    total += layout.children[1].y
  }
  let elapsed = @bench.monotonic_clock_end(start) / iterations.to_double()
  println(
    "n=\{n} converted=\{converted} y_sum=\{total} hits=\{stats.cache_hits} misses=\{stats.cache_misses}",
  )
  println("to_node us/op=\{conversion} incremental us/op=\{elapsed}")
}

///|
fn main {
  @dispatch.setup()
  for n in [10, 100, 1000] {
    run(n)
  }
}
