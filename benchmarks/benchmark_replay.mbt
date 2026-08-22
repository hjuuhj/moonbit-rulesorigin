///|
pub(all) struct BenchmarkDigest {
  fixture_name : String
  fixture_version : String
  case_count : Int
  passed_cases : Int
  failed_cases : Int
  operation_count : Int
  signature : String
} derive(Debug, Eq)

///|
pub fn BenchmarkDigest::same_as(
  self : BenchmarkDigest,
  other : BenchmarkDigest,
) -> Bool {
  self.fixture_name == other.fixture_name &&
  self.fixture_version == other.fixture_version &&
  self.case_count == other.case_count &&
  self.passed_cases == other.passed_cases &&
  self.failed_cases == other.failed_cases &&
  self.operation_count == other.operation_count &&
  self.signature == other.signature
}

///|
pub fn BenchmarkDigest::label(self : BenchmarkDigest) -> String {
  self.fixture_name +
  "@" +
  self.fixture_version +
  ";cases=" +
  self.case_count.to_string() +
  ";ops=" +
  self.operation_count.to_string()
}

///|
pub fn BenchmarkDigest::has_failures(self : BenchmarkDigest) -> Bool {
  self.failed_cases > 0
}

///|
fn result_signature(result : BenchmarkCaseResult) -> String {
  result.case_id +
  ":" +
  result.expected_status +
  ":" +
  result.observed_status +
  ":" +
  result.operation_count.to_string() +
  ":" +
  result.passed.to_string()
}

///|
pub fn BenchmarkSummary::digest(self : BenchmarkSummary) -> BenchmarkDigest {
  let parts : Array[String] = []
  for result in self.results_list {
    parts.push(result_signature(result))
  }
  {
    fixture_name: self.fixture_name,
    fixture_version: self.fixture_version,
    case_count: self.case_count,
    passed_cases: self.passed_cases,
    failed_cases: self.failed_cases,
    operation_count: self.operation_count,
    signature: parts.join("|"),
  }
}

///|
pub fn BenchmarkSummary::replay_message(
  self : BenchmarkSummary,
  other : BenchmarkSummary,
) -> String {
  if self.digest().same_as(other.digest()) {
    "replay:identical"
  } else {
    "replay:changed"
  }
}

///|
pub fn BenchmarkSummary::case_signatures(
  self : BenchmarkSummary,
) -> Array[String] {
  let result : Array[String] = []
  for item in self.results_list {
    result.push(result_signature(item))
  }
  result
}

///|
pub fn BenchmarkSummary::failed_case_ids(
  self : BenchmarkSummary,
) -> Array[String] {
  let result : Array[String] = []
  for item in self.results_list {
    if !item.passed {
      result.push(item.case_id)
    }
  }
  result
}

///|
pub fn BenchmarkSummary::operation_delta(
  self : BenchmarkSummary,
  expected : BenchmarkFixture,
) -> Int {
  self.operation_count - expected.expected_operations()
}

///|
pub fn BenchmarkSummary::is_operation_stable(
  self : BenchmarkSummary,
  expected : BenchmarkFixture,
) -> Bool {
  self.operation_delta(expected) == 0
}

///|
pub fn BenchmarkSummary::replay_lines(self : BenchmarkSummary) -> Array[String] {
  let result : Array[String] = []
  let digest = self.digest()
  result.push(digest.label())
  result.push("signature=" + digest.signature)
  for item in self.results_list {
    result.push(item.case_id + "=" + item.observed_status)
  }
  result
}

///|
pub fn BenchmarkSummary::acceptance_status(self : BenchmarkSummary) -> String {
  if self.failed_cases > 0 {
    "failed-cases"
  } else if self.operation_count == 0 && self.case_count > 0 {
    "no-operations"
  } else {
    "passed"
  }
}

///|
pub fn BenchmarkSummary::acceptance_lines(
  self : BenchmarkSummary,
) -> Array[String] {
  let result : Array[String] = []
  result.push("status=" + self.acceptance_status())
  result.push("cases=" + self.case_count.to_string())
  result.push("passed=" + self.passed_cases.to_string())
  result.push("failed=" + self.failed_cases.to_string())
  result.push("operations=" + self.operation_count.to_string())
  result
}

///|
pub fn BenchmarkFixture::case_ids_by_work(
  self : BenchmarkFixture,
) -> Array[String] {
  let result : Array[(String, Int)] = []
  for item in self.cases_list {
    result.push((item.id, item.work_units()))
  }
  for i in 0..<result.length() {
    for j in (i + 1)..<result.length() {
      if result[j].1 > result[i].1 {
        let item = result[i]
        result[i] = result[j]
        result[j] = item
      }
    }
  }
  let ids : Array[String] = []
  for item in result {
    ids.push(item.0)
  }
  ids
}

///|
pub fn BenchmarkFixture::work_units_by_case(
  self : BenchmarkFixture,
) -> Array[(String, Int)] {
  let result : Array[(String, Int)] = []
  for item in self.cases_list {
    result.push((item.id, item.work_units()))
  }
  result
}
