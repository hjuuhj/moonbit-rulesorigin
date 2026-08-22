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

///|
test "portfolio filters qualifying candidates and computes a risk budget" {
  let base = @planning.Scenario::new(
    product_id="router",
    product_value_units=10000,
    originating_units=8000,
    total_units=10000,
    threshold_basis_points=6000,
    target_region="CN",
    allowed_regions=["CN", "JP"],
  )
  let first = try! base.apply(
    @planning.Substitution::new(
      id="p-cn",
      material_id="chip",
      delta_value_units=-100,
      origin=@core.OriginStatus::Originating,
      region="CN",
      supplier="a",
    ),
  )
  let second = try! base.apply(
    @planning.Substitution::new(
      id="p-jp",
      material_id="chip",
      delta_value_units=200,
      origin=@core.OriginStatus::Originating,
      region="JP",
      supplier="b",
    ),
  )
  let portfolio = @planning.ScenarioPortfolio::new(id="router-options")
  portfolio.add(first)
  portfolio.add(second)
  inspect(portfolio.qualified().length(), content="2")
  inspect(portfolio.best_saving().substitution_id, content="p-cn")
  inspect(portfolio.within_risk(maximum=0).length(), content="2")
  inspect(portfolio.summary().candidate_count, content="2")
}

///|
test "portfolio pareto frontier keeps non-dominated sourcing options" {
  let portfolio = @planning.ScenarioPortfolio::new(id="frontier")
  portfolio.add({
    scenario_id: "router",
    substitution_id: "fast",
    qualified: true,
    rvc_basis_points: 7000,
    total_units: 10000,
    originating_units: 7000,
    value_delta_units: 100,
    violations: [],
    warnings: [],
  })
  portfolio.add({
    scenario_id: "router",
    substitution_id: "cheap",
    qualified: true,
    rvc_basis_points: 6500,
    total_units: 10000,
    originating_units: 6500,
    value_delta_units: -200,
    violations: [],
    warnings: [],
  })
  portfolio.add({
    scenario_id: "router",
    substitution_id: "dominated",
    qualified: true,
    rvc_basis_points: 6400,
    total_units: 10000,
    originating_units: 6400,
    value_delta_units: 50,
    violations: [],
    warnings: [],
  })
  inspect(portfolio.pareto_frontier().length(), content="2")
}

///|
test "portfolio ranking combines qualification, risk, and savings" {
  let portfolio = @planning.ScenarioPortfolio::new(id="ranked")
  portfolio.add({
    scenario_id: "router",
    substitution_id: "safe",
    qualified: true,
    rvc_basis_points: 8000,
    total_units: 10000,
    originating_units: 8000,
    value_delta_units: -100,
    violations: [],
    warnings: [],
  })
  portfolio.add({
    scenario_id: "router",
    substitution_id: "risky",
    qualified: false,
    rvc_basis_points: 5000,
    total_units: 10000,
    originating_units: 5000,
    value_delta_units: -500,
    violations: ["region"],
    warnings: [],
  })
  let ranking = portfolio.ranking()
  inspect(ranking.length(), content="2")
  inspect(ranking[0].candidate_id, content="safe")
  inspect(portfolio.rank_lines()[0].contains("safe"), content="true")
}

///|
test "unknown origin is insufficient information rather than failure" {
  let base = @planning.Scenario::new(
    product_id="router",
    product_value_units=10000,
    originating_units=8000,
    total_units=10000,
    threshold_basis_points=6000,
    target_region="CN",
  )
  let result = try! base.apply(
    @planning.Substitution::new(
      id="unknown",
      material_id="chip",
      delta_value_units=0,
      origin=@core.OriginStatus::Unknown,
      region="CN",
      supplier="supplier-a",
    ),
  )
  inspect(result.status(), content="insufficient_information")
  inspect(result.violations.length(), content="0")
}

///|
test "apply_many preserves invalid candidate diagnostics" {
  let base = @planning.Scenario::new(
    product_id="router",
    product_value_units=10000,
    originating_units=8000,
    total_units=10000,
    threshold_basis_points=6000,
    target_region="CN",
  )
  let results = base.apply_many([
    @planning.Substitution::new(
      id="",
      material_id="chip",
      delta_value_units=0,
      origin=@core.OriginStatus::Originating,
      region="CN",
      supplier="supplier-a",
    ),
  ])
  inspect(results.length(), content="1")
  inspect(results[0].violations[0], content="invalid candidate: ")
}
