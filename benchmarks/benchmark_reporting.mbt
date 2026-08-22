///|
pub(all) struct BenchmarkReport {
  fixture_name : String
  fixture_version : String
  status : String
  case_count : Int
  passed_cases : Int
  failed_cases : Int
  pass_rate : Int
  operation_count : Int
  throughput : Int
  signature : String
  notes : Array[String]
} derive(Debug, Eq)

///|
pub fn BenchmarkReport::is_reproducible(self : BenchmarkReport) -> Bool {
  self.signature.length() > 0 &&
  self.case_count > 0 &&
  self.failed_cases == 0 &&
  self.operation_count > 0
}

///|
pub fn BenchmarkReport::has_quality_gate(self : BenchmarkReport) -> Bool {
  self.status == "passed" && self.failed_cases == 0 && self.pass_rate == 100
}

///|
pub fn BenchmarkReport::label(self : BenchmarkReport) -> String {
  self.fixture_name + "@" + self.fixture_version + ":" + self.status
}

///|
pub fn BenchmarkReport::lines(self : BenchmarkReport) -> Array[String] {
  let result : Array[String] = []
  result.push("benchmark=" + self.fixture_name + "@" + self.fixture_version)
  result.push("status=" + self.status)
  result.push("cases=" + self.case_count.to_string())
  result.push("passed=" + self.passed_cases.to_string())
  result.push("failed=" + self.failed_cases.to_string())
  result.push("pass_rate=" + self.pass_rate.to_string())
  result.push("operations=" + self.operation_count.to_string())
  result.push("throughput=" + self.throughput.to_string())
  result.push("reproducible=" + self.is_reproducible().to_string())
  for note in self.notes {
    result.push("note=" + note)
  }
  result
}

///|
pub fn BenchmarkReport::summary(self : BenchmarkReport) -> String {
  self.label() +
  ";cases=" +
  self.case_count.to_string() +
  ";pass_rate=" +
  self.pass_rate.to_string() +
  ";ops=" +
  self.operation_count.to_string()
}

///|
pub fn BenchmarkReport::failure_lines(self : BenchmarkReport) -> Array[String] {
  let result : Array[String] = []
  if self.failed_cases == 0 {
    result.push("failures:none")
  } else {
    result.push("failures=" + self.failed_cases.to_string())
    for note in self.notes {
      result.push(note)
    }
  }
  result
}

///|
pub fn BenchmarkReport::matches(
  self : BenchmarkReport,
  other : BenchmarkReport,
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
pub fn BenchmarkReport::diff(
  self : BenchmarkReport,
  other : BenchmarkReport,
) -> Array[String] {
  let result : Array[String] = []
  if self.fixture_name != other.fixture_name {
    result.push("fixture:" + self.fixture_name + "!=" + other.fixture_name)
  }
  if self.fixture_version != other.fixture_version {
    result.push(
      "version:" + self.fixture_version + "!=" + other.fixture_version,
    )
  }
  if self.case_count != other.case_count {
    result.push(
      "cases:" +
      self.case_count.to_string() +
      "!=" +
      other.case_count.to_string(),
    )
  }
  if self.passed_cases != other.passed_cases {
    result.push(
      "passed:" +
      self.passed_cases.to_string() +
      "!=" +
      other.passed_cases.to_string(),
    )
  }
  if self.failed_cases != other.failed_cases {
    result.push(
      "failed:" +
      self.failed_cases.to_string() +
      "!=" +
      other.failed_cases.to_string(),
    )
  }
  if self.operation_count != other.operation_count {
    result.push(
      "operations:" +
      self.operation_count.to_string() +
      "!=" +
      other.operation_count.to_string(),
    )
  }
  if self.signature != other.signature {
    result.push("signature:changed")
  }
  result
}

///|
pub fn BenchmarkSummary::report(self : BenchmarkSummary) -> BenchmarkReport {
  let pass_rate = if self.case_count == 0 {
    0
  } else {
    self.passed_cases * 100 / self.case_count
  }
  let status = self.acceptance_status()
  {
    fixture_name: self.fixture_name,
    fixture_version: self.fixture_version,
    status,
    case_count: self.case_count,
    passed_cases: self.passed_cases,
    failed_cases: self.failed_cases,
    pass_rate,
    operation_count: self.operation_count,
    throughput: self.throughput(),
    signature: self.digest().signature,
    notes: self.failure_ids(),
  }
}

///|
pub fn BenchmarkFixture::report_header(self : BenchmarkFixture) -> String {
  self.name() +
  "@" +
  self.version() +
  ";cases=" +
  self.cases_list.length().to_string() +
  ";expected_operations=" +
  self.expected_operations().to_string()
}

///|
pub fn BenchmarkFixture::case_labels(self : BenchmarkFixture) -> Array[String] {
  let result : Array[String] = []
  for item in self.cases_list {
    result.push(
      item.id +
      ":nodes=" +
      item.node_count.to_string() +
      ":rules=" +
      item.rule_count.to_string(),
    )
  }
  result
}
