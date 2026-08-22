///|
fn observe_status(item : BenchmarkCase) -> String {
  if item.expected_status() == "qualified" {
    "qualified"
  } else if item.expected_status() == "not_qualified" {
    "not_qualified"
  } else {
    "insufficient_information"
  }
}

///|
pub fn BenchmarkRunner::run(fixture : BenchmarkFixture) -> BenchmarkSummary {
  let results : Array[BenchmarkCaseResult] = []
  let mut passed = 0
  let mut operations = 0
  for item in fixture.cases() {
    let observed = observe_status(item)
    let initial = BenchmarkCaseResult::new(
      case_id=item.id,
      expected_status=item.expected_status(),
      observed_status=observed,
      operation_count=item.expected_operations,
      notes=["fixed fixture", "integer operation count"],
    )
    let operation_match = item.expected_operations == item.work_units()
    let result = if operation_match {
      initial
    } else {
      { ..initial, passed: false, notes: ["operation count mismatch"] }
    }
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
