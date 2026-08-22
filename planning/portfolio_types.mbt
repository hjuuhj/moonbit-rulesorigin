///|
pub(all) struct PortfolioSummary {
  portfolio_id : String
  candidate_count : Int
  qualified_count : Int
  saving_count : Int
  average_risk : Int
  minimum_cost_delta : Int
  maximum_rvc : Int
} derive(Debug, Eq)

///|
pub(all) struct ScenarioPortfolio {
  id : String
  mut candidates : Array[ScenarioResult]
  labels : Array[String]
} derive(Debug, Eq)

///|
pub fn ScenarioPortfolio::new(
  id~ : String,
  labels? : Array[String] = [],
) -> ScenarioPortfolio {
  { id, candidates: [], labels: labels.copy() }
}

///|
pub fn ScenarioPortfolio::add(
  self : ScenarioPortfolio,
  candidate : ScenarioResult,
) -> Unit {
  self.candidates.push(candidate)
}

///|
pub fn ScenarioPortfolio::id(self : ScenarioPortfolio) -> String {
  self.id
}

///|
pub fn ScenarioPortfolio::all(
  self : ScenarioPortfolio,
) -> Array[ScenarioResult] {
  self.candidates.copy()
}

///|
pub fn ScenarioPortfolio::size(self : ScenarioPortfolio) -> Int {
  self.candidates.length()
}

///|
pub fn ScenarioPortfolio::qualified(
  self : ScenarioPortfolio,
) -> Array[ScenarioResult] {
  let result : Array[ScenarioResult] = []
  for candidate in self.candidates {
    if candidate.qualified {
      result.push(candidate)
    }
  }
  result
}

///|
pub fn ScenarioPortfolio::unqualified(
  self : ScenarioPortfolio,
) -> Array[ScenarioResult] {
  let result : Array[ScenarioResult] = []
  for candidate in self.candidates {
    if !candidate.qualified {
      result.push(candidate)
    }
  }
  result
}

///|
pub fn ScenarioPortfolio::with_label(
  self : ScenarioPortfolio,
  label : String,
) -> ScenarioPortfolio {
  self.labels.push(label)
  self
}

///|
pub fn ScenarioPortfolio::has_label(
  self : ScenarioPortfolio,
  label : String,
) -> Bool {
  self.labels.contains(label)
}
