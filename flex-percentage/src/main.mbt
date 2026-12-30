///|
// The outer flex direction makes the parent's cross axis the outer main axis.
fn run(
  row : Bool,
  name : String,
  outer : Double,
  base : Double,
  lower : Double,
  upper : Double,
  pad : Double,
  fraction : Double,
) -> Unit {
  @layout.reset_intrinsic_cache()
  @block.clear_block_intrinsic_caches()
  let common = {
    ..@style.Style::default(),
    display: Flex,
    box_sizing: BorderBox,
    align_items: Center,
    min_width: Length(0.0),
    min_height: Length(0.0),
  }
  let minimum = name == "minimum"
  let child = @node.Node::new(
    "child",
    {
      ..common,
      width: Length(18.0),
      height: Length(18.0),
      flex_shrink: 0.0,
      min_width: if minimum {
        Percent(fraction)
      } else {
        Length(0.0)
      },
      min_height: if minimum {
        Percent(fraction)
      } else {
        Length(0.0)
      },
      max_width: if minimum {
        Auto
      } else {
        Percent(fraction)
      },
      max_height: if minimum {
        Auto
      } else {
        Percent(fraction)
      },
    },
    [],
  )
  let parent = @node.Node::new(
    "parent",
    {
      ..common,
      flex_direction: if row {
        Row
      } else {
        Column
      },
      flex_shrink: 1.0,
      width: Length(if row { 60.0 } else { base }),
      height: Length(if row { base } else { 60.0 }),
      min_width: Length(if row { 0.0 } else { lower }),
      min_height: Length(if row { lower } else { 0.0 }),
      max_width: Length(if row { 100.0 } else { upper }),
      max_height: Length(if row { upper } else { 100.0 }),
      padding: @values.Rect::all(Length(pad)),
    },
    [child],
  )
  let w = if row { 60.0 } else { outer }
  let h = if row { outer } else { 60.0 }
  let root = @node.Node::new(
    "root",
    {
      ..common,
      flex_direction: if row {
        Column
      } else {
        Row
      },
      width: Length(w),
      height: Length(h),
    },
    [parent],
  )
  let p = @layout.compute_layout_in_context(root, {
      available_width: w,
      available_height: Some(h),
      sizing_mode: Definite,
      viewport_width: w,
      viewport_height: h,
      stretch_width: false,
      stretch_height: false,
    }).children[0]
  let c = p.children[0]
  let axis = if row { "row" } else { "column" }
  let size = if row { p.height } else { p.width }
  let actual = if row { c.height } else { c.width }
  let offset = if row { c.y } else { c.x }
  let inner = size - 2.0 * pad
  let expected = if minimum {
    18.0.max(inner * fraction)
  } else {
    18.0.min(inner * fraction)
  }
  println("\{axis} \{name} \{size} \{inner} \{expected} \{actual} \{offset}")
}

///|
fn main {
  println("axis case parent content expected child offset")
  for row in [true, false] {
    run(row, "minimum", 80.0, 48.0, 0.0, 100.0, 4.0, 0.5)
    run(row, "plain", 60.0, 12.0, 0.0, 100.0, 0.0, 1.0)
    run(row, "padded", 60.0, 16.0, 0.0, 100.0, 3.0, 1.0)
    run(row, "half", 60.0, 24.0, 0.0, 100.0, 4.0, 0.5)
    run(row, "max", 60.0, 40.0, 0.0, 16.0, 3.0, 1.0)
    run(row, "shrink", 12.0, 40.0, 0.0, 100.0, 3.0, 1.0)
    run(row, "min", 60.0, 8.0, 32.0, 100.0, 3.0, 1.0)
    run(row, "click", 60.0, 40.0, 0.0, 10.0, 2.0, 1.0)
    run(row, "zero", 60.0, 6.0, 0.0, 100.0, 3.0, 1.0)
  }
}
