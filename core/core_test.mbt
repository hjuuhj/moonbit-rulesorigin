///|
test "rejects negative product value" {
  try
    Product::new(
      id="phone",
      code="8517.13",
      value_units=-1,
      origin=OriginStatus::Unknown,
    )
  catch {
    InputError::NegativeValue(field) =>
      inspect(field, content="product.value_units")
    _ => fail("unexpected input error")
  } noraise {
    _ => fail("expected an input error")
  }
}

///|
test "agreement keeps an explicit effective date" {
  let agreement = AgreementVersion::new(
    id="RCEP",
    version="2026.1",
    effective_date="2026-01-01",
    members=["CN", "JP"],
    accumulation=AccumulationMode::Regional,
  )
  inspect(agreement.effective_date, content="2026-01-01")
}

///|
test "date validation rejects impossible calendar dates" {
  try validate_date("2026-99-99") catch {
    InputError::InvalidDate(value) => inspect(value, content="2026-99-99")
    _ => fail("unexpected date error")
  } noraise {
    _ => fail("expected invalid date error")
  }
  inspect(validate_date("2024-02-29"), content="2024-02-29")
}
