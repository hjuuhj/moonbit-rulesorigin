///|
test "tariff shift rules compare the requested code level" {
  let ctc = @rules.TariffShiftRule::new(kind=@rules.TariffShiftKind::Ctc)
  let cth = @rules.TariffShiftRule::new(kind=@rules.TariffShiftKind::Cth)
  let cts = @rules.TariffShiftRule::new(kind=@rules.TariffShiftKind::Cts)
  assert_true(
    ctc.matches(input_code="8517.62", output_code="9417.13", exception=false),
  )
  assert_true(
    cth.matches(input_code="8517.62", output_code="8528.72", exception=false),
  )
  assert_true(
    cts.matches(input_code="8517.62", output_code="9403.20", exception=false),
  )
  assert_false(
    ctc.matches(input_code="8517.62", output_code="8517.13", exception=true),
  )
}

///|
test "rvc passes exactly at the integer threshold" {
  let build_down = @rules.RvcRule::new(
    id="rvc-down",
    formula=@rules.RvcFormula::BuildDown,
    threshold_basis_points=6000,
  )
  assert_true(build_down.passes(originating_units=6000, total_units=10000))
  assert_false(build_down.passes(originating_units=5999, total_units=10000))
}

///|
test "build-down uses non-originating value when supplied" {
  let build_down = @rules.RvcRule::new(
    id="rvc-down-supplier-value",
    formula=@rules.RvcFormula::BuildDown,
    threshold_basis_points=6000,
  )
  assert_true(
    build_down.passes(
      originating_units=1000,
      total_units=10000,
      non_originating_units=Some(4000),
    ),
  )
  assert_false(
    build_down.passes(
      originating_units=1000,
      total_units=10000,
      non_originating_units=Some(4001),
    ),
  )
}

///|
test "accumulation requires a member region" {
  let policy = @rules.AccumulationPolicy::new(
    mode=@core.AccumulationMode::Regional,
    members=["CN", "JP"],
  )
  assert_true(policy.allows(region="CN", supplier_region="JP"))
  assert_false(policy.allows(region="CN", supplier_region="US"))
}
