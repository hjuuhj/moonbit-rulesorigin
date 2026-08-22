///|
pub fn BenchmarkFixture::name(self : BenchmarkFixture) -> String {
  self.name
}

///|
pub fn BenchmarkFixture::version(self : BenchmarkFixture) -> String {
  self.version
}

///|
pub fn BenchmarkFixture::metadata(
  self : BenchmarkFixture,
) -> Array[(String, String)] {
  self.metadata.copy()
}

///|
pub fn BenchmarkFixture::has_case(self : BenchmarkFixture, id : String) -> Bool {
  self.case(id) is Some(_)
}

///|
pub fn BenchmarkFixture::valid(self : BenchmarkFixture) -> Bool {
  if self.cases_list.length() == 0 {
    return false
  }
  for item in self.cases_list {
    if !item.is_valid() {
      return false
    }
  }
  true
}

///|
pub fn BenchmarkFixture::status_counts(
  self : BenchmarkFixture,
  status : String,
) -> Int {
  let mut result = 0
  for item in self.cases_list {
    if item.expected_status() == status {
      result = result + 1
    }
  }
  result
}

///|
pub fn BenchmarkFixture::ids(self : BenchmarkFixture) -> Array[String] {
  let result : Array[String] = []
  for item in self.cases_list {
    result.push(item.id)
  }
  result
}

///|
pub fn BenchmarkFixture::with_metadata(
  self : BenchmarkFixture,
  key : String,
  value : String,
) -> BenchmarkFixture {
  self.metadata.push((key, value))
  self
}

///|
pub fn BenchmarkFixture::total_value(self : BenchmarkFixture) -> Int {
  let mut result = 0
  for item in self.cases_list {
    result = result + item.value_sum()
  }
  result
}
