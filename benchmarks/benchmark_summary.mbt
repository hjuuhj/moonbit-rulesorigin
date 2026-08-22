///|
pub fn BenchmarkSummary::render(self : BenchmarkSummary) -> String {
  let timing = match self.caller_ticks {
    Some(_) => "caller-supplied"
    None => "not-measured"
  }
  "fixture=" +
  self.fixture_name +
  " cases=" +
  self.case_count.to_string() +
  " passed=" +
  self.passed_cases.to_string() +
  " failed=" +
  self.failed_cases.to_string() +
  " operations=" +
  self.operation_count.to_string() +
  " engine=evaluate.Evaluator" +
  " wall_clock=" +
  timing
}

///|
pub fn BenchmarkSummary::fixture_label(self : BenchmarkSummary) -> String {
  self.fixture_name + "@" + self.fixture_version
}

///|
pub fn BenchmarkSummary::failure_ids(self : BenchmarkSummary) -> Array[String] {
  let result : Array[String] = []
  for item in self.results_list {
    if !item.passed {
      result.push(item.case_id)
    }
  }
  result
}

///|
pub fn BenchmarkSummary::operation_density(self : BenchmarkSummary) -> Int {
  if self.case_count == 0 {
    0
  } else {
    self.operation_count / self.case_count
  }
}

///|
pub fn BenchmarkSummary::message(self : BenchmarkSummary) -> String {
  if self.all_passed() {
    "all benchmark fixture expectations matched"
  } else {
    "benchmark fixture contains expectation mismatches"
  }
}

///|
pub fn BenchmarkCaseResult::render(self : BenchmarkCaseResult) -> String {
  self.case_id +
  ":" +
  self.observed_status +
  ":" +
  self.operation_count.to_string()
}

///|
pub fn BenchmarkCaseResult::is_regression(self : BenchmarkCaseResult) -> Bool {
  !self.passed
}
