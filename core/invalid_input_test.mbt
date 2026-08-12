///|
test "invalid identifiers are rejected at the model boundary" {
  try
    @core.Product::new(
      id="",
      code="8517.13",
      value_units=1,
      origin=@core.OriginStatus::Originating,
    )
  catch {
    @core.InputError::EmptyIdentifier(field) =>
      inspect(field, content="product.id")
    _ => fail("unexpected input error")
  } noraise {
    _ => fail("expected an input error")
  }
}
