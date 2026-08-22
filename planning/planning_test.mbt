///|
test "sensitivity analysis ranks substitutions by qualification and cost" {
  let base = @planning.Scenario::new(
    product_id="phone",
    product_value_units=10000,
    originating_units=7000,
    total_units=10000,
    threshold_basis_points=6000,
    target_region="CN",
    allowed_regions=["CN", "JP"],
  )
  let cheap = @planning.Substitution::new(
    id="candidate-cheap",
    material_id="chip",
    delta_value_units=-200,
    origin=@core.OriginStatus::Originating,
    region="CN",
    supplier="supplier-a",
  )
  let expensive = @planning.Substitution::new(
    id="candidate-expensive",
    material_id="chip",
    delta_value_units=300,
    origin=@core.OriginStatus::Originating,
    region="JP",
    supplier="supplier-b",
  )
  let report = @planning.SensitivityAnalysis::run(base~, substitutions=[
    cheap, expensive,
  ])
  inspect(report.results().length(), content="2")
  inspect(report.qualified_count(), content="2")
  debug_inspect(
    report.ranked_ids(),
    content="[\"candidate-cheap\", \"candidate-expensive\"]",
  )
  inspect(report.best().substitution_id, content="candidate-cheap")
}

///|
test "scenario reports missing candidates and hard constraints" {
  let base = @planning.Scenario::new(
    product_id="machine",
    product_value_units=10000,
    originating_units=6000,
    total_units=10000,
    threshold_basis_points=6000,
    target_region="CN",
  )
  let invalid = @planning.Substitution::new(
    id="candidate-invalid",
    material_id="motor",
    delta_value_units=-12000,
    origin=@core.OriginStatus::NonOriginating,
    region="US",
    supplier="supplier-c",
  )
  let result = try! base.apply(invalid)
  inspect(result.qualified, content="false")
  inspect(result.violations.length(), content="2")
  inspect(result.violations[0], content="total value must remain positive")
  inspect(
    result.violations[1],
    content="supplier region is outside target policy",
  )
  inspect(result.rvc_basis_points, content="0")
}
