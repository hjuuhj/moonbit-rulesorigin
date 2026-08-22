///|
pub(all) struct BenchmarkCaseResult {
  case_id : String
  expected_status : String
  observed_status : String
  operation_count : Int
  passed : Bool
  engine_executed : Bool
  notes : Array[String]
} derive(Debug, Eq)

///|
pub fn BenchmarkCaseResult::new(
  case_id~ : String,
  expected_status~ : String,
  observed_status~ : String,
  operation_count~ : Int,
  notes~ : Array[String],
  engine_executed? : Bool = false,
) -> BenchmarkCaseResult {
  {
    case_id,
    expected_status,
    observed_status,
    operation_count,
    passed: expected_status == observed_status,
    engine_executed,
    notes: notes.copy(),
  }
}

///|
pub(all) struct BenchmarkSummary {
  fixture_name : String
  fixture_version : String
  case_count : Int
  passed_cases : Int
  failed_cases : Int
  operation_count : Int
  results_list : Array[BenchmarkCaseResult]
  caller_ticks : Int?
} derive(Debug, Eq)

///|
pub fn BenchmarkSummary::throughput(self : BenchmarkSummary) -> Int {
  if self.case_count == 0 {
    0
  } else {
    self.operation_count / self.case_count
  }
}

///|
pub fn BenchmarkSummary::status_counts(
  self : BenchmarkSummary,
  status : String,
) -> Int {
  let mut result = 0
  for item in self.results_list {
    if item.observed_status == status {
      result = result + 1
    }
  }
  result
}

///|
pub fn BenchmarkSummary::results(
  self : BenchmarkSummary,
) -> Array[BenchmarkCaseResult] {
  self.results_list.copy()
}

///|
pub fn BenchmarkSummary::has_machine_timing(self : BenchmarkSummary) -> Bool {
  self.caller_ticks is Some(_)
}

///|
pub fn BenchmarkSummary::engine_executed(self : BenchmarkSummary) -> Bool {
  if self.results_list.length() == 0 {
    return false
  }
  for result in self.results_list {
    if !result.engine_executed {
      return false
    }
  }
  true
}

///|
pub fn BenchmarkSummary::with_caller_ticks(
  self : BenchmarkSummary,
  ticks : Int,
) -> BenchmarkSummary {
  { ..self, caller_ticks: Some(ticks) }
}
