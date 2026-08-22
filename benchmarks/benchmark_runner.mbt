///|
pub(all) struct BenchmarkRunner {
  name : String
} derive(Debug, Eq)

///|
pub fn BenchmarkRunner::new(name~ : String) -> BenchmarkRunner {
  { name, }
}

///|
pub fn BenchmarkRunner::name(self : BenchmarkRunner) -> String {
  self.name
}
