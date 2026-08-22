///|
pub fn BenchmarkFixture::validation_issues(
  self : BenchmarkFixture,
) -> Array[String] {
  let result : Array[String] = []
  for item in self.cases_list {
    if item.id == "" {
      result.push("case id is empty")
    }
    if item.node_count <= 0 {
      result.push(item.id + ":node count must be positive")
    }
    if item.rule_count <= 0 {
      result.push(item.id + ":rule count must be positive")
    }
    if item.expected_operations != item.work_units() {
      result.push(item.id + ":operation count mismatch")
    }
    if item.expected_status() != "qualified" &&
      item.expected_status() != "not_qualified" &&
      item.expected_status() != "insufficient_information" {
      result.push(item.id + ":unknown expected status")
    }
  }
  result
}

///|
pub fn BenchmarkFixture::is_acceptance_ready(self : BenchmarkFixture) -> Bool {
  self.valid() && self.validation_issues().length() == 0
}

///|
pub fn BenchmarkFixture::operation_mismatch_count(
  self : BenchmarkFixture,
) -> Int {
  let mut result = 0
  for item in self.cases_list {
    if item.expected_operations != item.work_units() {
      result = result + 1
    }
  }
  result
}

///|
pub fn BenchmarkFixture::status_matrix(
  self : BenchmarkFixture,
) -> Array[(String, Int)] {
  [
    ("qualified", self.status_counts("qualified")),
    ("not_qualified", self.status_counts("not_qualified")),
    ("insufficient_information", self.status_counts("insufficient_information")),
  ]
}

///|
pub fn BenchmarkFixture::node_histogram(
  self : BenchmarkFixture,
) -> Array[(Int, Int)] {
  let nodes : Array[Int] = []
  let counts : Array[Int] = []
  for item in self.cases_list {
    let mut found = false
    for index, node_count in nodes {
      if node_count == item.node_count {
        counts[index] = counts[index] + 1
        found = true
      }
    }
    if !found {
      nodes.push(item.node_count)
      counts.push(1)
    }
  }
  let result : Array[(Int, Int)] = []
  for index in 0..<nodes.length() {
    result.push((nodes[index], counts[index]))
  }
  result
}

///|
pub fn BenchmarkCase::status_is_known(self : BenchmarkCase) -> Bool {
  self.expected_status() == "qualified" ||
  self.expected_status() == "not_qualified" ||
  self.expected_status() == "insufficient_information"
}
