///|
pub(all) struct BenchmarkCase {
  id : String
  description : String
  node_count : Int
  rule_count : Int
  expected_status_value : String
  expected_operations : Int
  values : Array[Int]
} derive(Debug, Eq)

///|
pub fn BenchmarkCase::new(
  id~ : String,
  description~ : String,
  node_count~ : Int,
  rule_count~ : Int,
  expected_status~ : String,
  expected_operations~ : Int,
  values~ : Array[Int],
) -> BenchmarkCase {
  {
    id,
    description,
    node_count,
    rule_count,
    expected_status_value: expected_status,
    expected_operations,
    values: values.copy(),
  }
}

///|
pub fn BenchmarkCase::expected_status(self : BenchmarkCase) -> String {
  self.expected_status_value
}

///|
pub fn BenchmarkCase::work_units(self : BenchmarkCase) -> Int {
  self.node_count * self.rule_count
}

///|
pub fn BenchmarkCase::value_sum(self : BenchmarkCase) -> Int {
  let mut result = 0
  for value in self.values {
    result = result + value
  }
  result
}

///|
pub fn BenchmarkCase::is_valid(self : BenchmarkCase) -> Bool {
  self.node_count > 0 && self.rule_count > 0 && self.expected_operations >= 0
}

///|
pub(all) struct BenchmarkFixture {
  name : String
  version : String
  cases_list : Array[BenchmarkCase]
  metadata : Array[(String, String)]
} derive(Debug, Eq)

///|
pub fn BenchmarkFixture::new(
  name~ : String,
  version~ : String,
  cases~ : Array[BenchmarkCase],
  metadata? : Array[(String, String)] = [],
) -> BenchmarkFixture {
  { name, version, cases_list: cases.copy(), metadata: metadata.copy() }
}

///|
pub fn BenchmarkFixture::cases(self : BenchmarkFixture) -> Array[BenchmarkCase] {
  self.cases_list.copy()
}

///|
pub fn BenchmarkFixture::case(
  self : BenchmarkFixture,
  id : String,
) -> BenchmarkCase? {
  for item in self.cases_list {
    if item.id == id {
      return Some(item)
    }
  }
  None
}

///|
pub fn BenchmarkFixture::node_count(self : BenchmarkFixture) -> Int {
  let mut result = 0
  for item in self.cases_list {
    result = result + item.node_count
  }
  result
}

///|
pub fn BenchmarkFixture::rule_count(self : BenchmarkFixture) -> Int {
  let mut result = 0
  for item in self.cases_list {
    result = result + item.rule_count
  }
  result
}

///|
pub fn BenchmarkFixture::expected_operations(self : BenchmarkFixture) -> Int {
  let mut result = 0
  for item in self.cases_list {
    result = result + item.expected_operations
  }
  result
}
