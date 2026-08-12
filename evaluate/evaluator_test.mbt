///|
fn simple_agreement() -> @core.AgreementVersion {
  try! @core.AgreementVersion::new(
    id="RCEP",
    version="2026.1",
    effective_date="2026-01-01",
    members=["CN", "JP"],
    accumulation=@core.AccumulationMode::Regional,
  )
}

///|
fn simple_bom(origin : @core.OriginStatus) -> @evaluate.Bom raise Error {
  let bom = @evaluate.Bom::new(root="phone")
  bom.add_product(
    try! @core.Product::new(
      id="phone",
      code="8517.13",
      value_units=10000,
      origin~,
      region="CN",
    ),
  )
  bom.add_material(
    try! @core.MaterialNode::new(
      id="chip",
      code="8542.31",
      quantity=1,
      value_units=4000,
      origin~,
      region="JP",
    ),
  )
  bom.add_edge(parent="phone", child="chip", quantity=1, value_units=4000)
  bom
}

///|
test "qualified decision keeps the rule evaluation" {
  let rule = @rules.TariffShiftRule::new(kind=@rules.TariffShiftKind::Cts)
  let decision = @evaluate.Evaluator::evaluate(
    simple_bom(@core.OriginStatus::Originating),
    simple_agreement(),
    [@rules.OriginRule::TariffShift(rule)],
  )
  debug_inspect(decision.status(), content="Qualified")
  inspect(decision.rule_evaluations().length(), content="1")
}

///|
test "unknown material returns insufficient information" {
  let decision = @evaluate.Evaluator::evaluate(
    simple_bom(@core.OriginStatus::Unknown),
    simple_agreement(),
    [@rules.OriginRule::CompleteAcquisition("origin")],
  )
  debug_inspect(decision.status(), content="InsufficientInformation")
  inspect(decision.missing_fields().length(), content="1")
}

///|
test "minimal processing returns not qualified" {
  let bom = simple_bom(@core.OriginStatus::Originating)
  bom.add_process(
    try! @core.ProcessStep::new(
      id="pack",
      node_id="phone",
      kind="packing",
      country="CN",
      sequence=1,
    ),
  )
  let rule = try! @rules.MinimalProcessingRule::new(
    id="minimal",
    forbidden_kinds=["packing"],
  )
  let decision = @evaluate.Evaluator::evaluate(
    bom,
    simple_agreement(),
    [@rules.OriginRule::MinimalProcessing(rule)],
  )
  debug_inspect(decision.status(), content="NotQualified")
}
