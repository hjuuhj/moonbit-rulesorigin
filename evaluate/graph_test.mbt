///|
fn product(id : String) -> @core.Product {
  try! @core.Product::new(
    id~,
    code="8517.13",
    value_units=10000,
    origin=@core.OriginStatus::Unknown,
  )
}

///|
fn material(id : String) -> @core.MaterialNode {
  try! @core.MaterialNode::new(
    id~,
    code="8517.62",
    quantity=1,
    value_units=1000,
    origin=@core.OriginStatus::Originating,
  )
}

///|
test "builds a valid multi-level bom" {
  let bom = @evaluate.Bom::new(root="phone")
  bom.add_product(product("phone"))
  bom.add_material(material("board"))
  bom.add_material(material("chip"))
  bom.add_edge(parent="phone", child="board", quantity=1, value_units=5000)
  bom.add_edge(parent="board", child="chip", quantity=1, value_units=1000)
  debug_inspect(
    bom.topological_order(),
    content="[\"chip\", \"board\", \"phone\"]",
  )
}

///|
test "rejects a missing child reference" {
  let bom = @evaluate.Bom::new(root="phone")
  bom.add_product(product("phone"))
  try
    bom.add_edge(parent="phone", child="missing", quantity=1, value_units=1)
  catch {
    @evaluate.GraphError::UnknownNode(id) => inspect(id, content="missing")
    _ => fail("unexpected graph error")
  } noraise {
    _ => fail("expected graph error")
  }
}

///|
test "rejects a bom cycle" {
  let bom = @evaluate.Bom::new(root="phone")
  bom.add_product(product("phone"))
  bom.add_material(material("board"))
  bom.add_edge(parent="phone", child="board", quantity=1, value_units=1)
  bom.add_edge(parent="board", child="phone", quantity=1, value_units=1)
  try bom.validate() catch {
    @evaluate.GraphError::Cycle(nodes) =>
      debug_inspect(nodes, content="[\"phone\", \"board\"]")
    _ => fail("unexpected graph error")
  } noraise {
    _ => fail("expected cycle error")
  }
}
