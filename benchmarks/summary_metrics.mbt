///|
pub fn BenchmarkSummary::regression_rate(self : BenchmarkSummary) -> Int {
  if self.case_count == 0 {
    0
  } else {
    self.failed_cases * 10000 / self.case_count
  }
}

///|
pub fn BenchmarkSummary::operation_mismatch_count(
  self : BenchmarkSummary,
) -> Int {
  let mut result = 0
  for item in self.results_list {
    for note in item.notes {
      if note == "operation count mismatch" {
        result = result + 1
      }
    }
  }
  result
}

///|
pub fn BenchmarkSummary::status_matrix(
  self : BenchmarkSummary,
) -> Array[(String, Int)] {
  [
    ("qualified", self.status_counts("qualified")),
    ("not_qualified", self.status_counts("not_qualified")),
    ("insufficient_information", self.status_counts("insufficient_information")),
  ]
}

///|
pub fn BenchmarkSummary::operation_per_node(
  self : BenchmarkSummary,
  nodes : Int,
) -> Int {
  if nodes <= 0 {
    0
  } else {
    self.operation_count / nodes
  }
}

///|
pub fn BenchmarkSummary::reproducible(self : BenchmarkSummary) -> Bool {
  !self.has_machine_timing() && self.engine_executed() && self.all_passed()
}

///|
pub fn BenchmarkSummary::acceptance_message(self : BenchmarkSummary) -> String {
  if self.failed_cases == 0 && self.reproducible() {
    "fixture expectations and deterministic counters are valid"
  } else {
    "fixture requires review before comparison"
  }
}

///|
pub fn BenchmarkCaseResult::notes_text(self : BenchmarkCaseResult) -> String {
  let builder = StringBuilder(size_hint=64)
  for note in self.notes {
    if builder.to_string() != "" {
      builder.write_char(';')
    }
    builder.write_string(note)
  }
  builder.to_string()
}

///|
pub fn BenchmarkFixture::case_operation_total(
  self : BenchmarkFixture,
  ids : Array[String],
) -> Int {
  let mut result = 0
  for id in ids {
    match self.case(id) {
      Some(item) => result = result + item.expected_operations
      None => ()
    }
  }
  result
}
