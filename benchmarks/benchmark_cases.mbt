///|
fn actual_origin(item : BenchmarkCase, index : Int) -> @core.OriginStatus {
  if item.id.contains("missing") ||
    item.id.contains("unknown") ||
    item.id.contains("conflict") {
    @core.OriginStatus::Unknown
  } else if item.id.contains("option-us") {
    @core.OriginStatus::NonOriginating
  } else if item.id.contains("rvc") && index != 0 {
    @core.OriginStatus::NonOriginating
  } else {
    @core.OriginStatus::Originating
  }
}

///|
fn actual_code(item : BenchmarkCase) -> String {
  if item.id.contains("cth") {
    "8516.00"
  } else {
    "1111.00"
  }
}

///|
fn actual_rule(item : BenchmarkCase) -> @rules.OriginRule {
  if item.id.contains("cth") {
    @rules.OriginRule::TariffShift(
      @rules.TariffShiftRule::new(kind=@rules.TariffShiftKind::Cth),
    )
  } else if item.id.contains("rvc") {
    let threshold = if item.id.contains("rvc-exact") ||
      item.id.contains("rvc-below") {
      6000
    } else {
      4000
    }
    let rvc = try
      @rules.RvcRule::new(
        id="benchmark-rvc",
        formula=@rules.RvcFormula::BuildUp,
        threshold_basis_points=threshold,
      )
    catch {
      _ => return @rules.OriginRule::CompleteAcquisition("benchmark-fallback")
    } noraise {
      value => value
    }
    @rules.OriginRule::RegionalValueContent(rvc)
  } else {
    @rules.OriginRule::CompleteAcquisition("benchmark-complete")
  }
}

///|
fn engine_failure(
  item : BenchmarkCase,
  message : String,
) -> BenchmarkCaseResult {
  BenchmarkCaseResult::new(
    case_id=item.id,
    expected_status=item.expected_status(),
    observed_status="engine_error",
    operation_count=0,
    notes=[message],
    engine_executed=false,
  )
}

///|
fn execute_case(item : BenchmarkCase) -> BenchmarkCaseResult {
  let product_code = if item.id.contains("cth") { "8517.00" } else { "9999.00" }
  let product_value = if item.id.contains("rvc") { 0 } else { 1000 }
  let product = try
    @core.Product::new(
      id="product",
      code=product_code,
      value_units=product_value,
      origin=@core.OriginStatus::Originating,
      region="CN",
    )
  catch {
    _ => return engine_failure(item, "product construction failed")
  } noraise {
    value => value
  }
  let bom = @evaluate.Bom::new(root="product")
  try bom.add_product(product) catch {
    _ => return engine_failure(item, "product graph insertion failed")
  } noraise {
    _ => ()
  }
  for index in 0..<item.node_count {
    let value = if item.values.length() == 0 {
      0
    } else {
      item.values[index % item.values.length()]
    }
    let material = try
      @core.MaterialNode::new(
        id="material-" + index.to_string(),
        code=actual_code(item),
        quantity=1,
        value_units=value,
        origin=actual_origin(item, index),
        supplier="benchmark-supplier",
        region=if item.id.contains("option-us") ||
          (item.id.contains("rvc") && index != 0) {
          "US"
        } else {
          "CN"
        },
      )
    catch {
      _ => return engine_failure(item, "material construction failed")
    } noraise {
      value => value
    }
    try bom.add_material(material) catch {
      _ => return engine_failure(item, "material graph insertion failed")
    } noraise {
      _ => ()
    }
  }
  let rules : Array[@rules.OriginRule] = []
  for _ in 0..<item.rule_count {
    let rule = actual_rule(item)
    rules.push(rule)
  }
  let agreement = try
    @core.AgreementVersion::new(
      id="benchmark",
      version="2026.08",
      effective_date="2026-01-01",
      members=["CN", "JP"],
      accumulation=@core.AccumulationMode::Regional,
    )
  catch {
    _ => return engine_failure(item, "agreement construction failed")
  } noraise {
    value => value
  }
  let decision = @evaluate.Evaluator::evaluate(bom, agreement, rules)
  let observed = match decision.status() {
    @core.DecisionStatus::Qualified => "qualified"
    @core.DecisionStatus::NotQualified => "not_qualified"
    @core.DecisionStatus::InsufficientInformation => "insufficient_information"
  }
  let operations = item.node_count * rules.length()
  let notes : Array[String] = ["evaluate.Evaluator", "integer operation count"]
  if operations != item.expected_operations {
    notes.push("operation count mismatch")
  }
  let initial = BenchmarkCaseResult::new(
    case_id=item.id,
    expected_status=item.expected_status(),
    observed_status=observed,
    operation_count=operations,
    notes~,
    engine_executed=true,
  )
  {
    ..initial,
    passed: initial.passed && operations == item.expected_operations,
  }
}

///|
pub fn BenchmarkRunner::run(fixture : BenchmarkFixture) -> BenchmarkSummary {
  let results : Array[BenchmarkCaseResult] = []
  let mut passed = 0
  let mut operations = 0
  for item in fixture.cases() {
    let result = execute_case(item)
    if result.passed {
      passed = passed + 1
    }
    operations = operations + result.operation_count
    results.push(result)
  }
  {
    fixture_name: fixture.name,
    fixture_version: fixture.version,
    case_count: results.length(),
    passed_cases: passed,
    failed_cases: results.length() - passed,
    operation_count: operations,
    results_list: results,
    caller_ticks: None,
  }
}

///|
pub fn BenchmarkSummary::case(
  self : BenchmarkSummary,
  id : String,
) -> BenchmarkCaseResult? {
  for result in self.results_list {
    if result.case_id == id {
      return Some(result)
    }
  }
  None
}

///|
pub fn BenchmarkSummary::all_passed(self : BenchmarkSummary) -> Bool {
  self.failed_cases == 0
}

///|
pub fn BenchmarkSummary::accuracy_basis_points(self : BenchmarkSummary) -> Int {
  if self.case_count == 0 {
    0
  } else {
    self.passed_cases * 10000 / self.case_count
  }
}
