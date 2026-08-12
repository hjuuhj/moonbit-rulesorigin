///|
test "public core status is available" {
  let product = @core.Product::new(
    id="phone",
    code="8517.13",
    value_units=10000,
    origin=@core.OriginStatus::Unknown,
  )
  inspect(product.id, content="phone")
  debug_inspect(@core.DecisionStatus::Qualified, content="Qualified")
}
