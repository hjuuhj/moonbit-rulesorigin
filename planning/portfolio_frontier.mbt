///|
fn dominates(left : ScenarioResult, right : ScenarioResult) -> Bool {
  if !left.qualified {
    return false
  }
  if left.rvc_basis_points < right.rvc_basis_points {
    return false
  }
  if left.value_delta_units > right.value_delta_units {
    return false
  }
  left.rvc_basis_points > right.rvc_basis_points ||
  left.value_delta_units < right.value_delta_units
}

///|
pub fn ScenarioPortfolio::pareto_frontier(
  self : ScenarioPortfolio,
) -> Array[ScenarioResult] {
  let result : Array[ScenarioResult] = []
  for candidate in self.candidates {
    let mut dominated = false
    for other in self.candidates {
      if other.substitution_id != candidate.substitution_id &&
        dominates(other, candidate) {
        dominated = true
      }
    }
    if !dominated {
      result.push(candidate)
    }
  }
  result
}

///|
pub fn ScenarioPortfolio::dominated(
  self : ScenarioPortfolio,
) -> Array[ScenarioResult] {
  let frontier = self.pareto_frontier()
  let result : Array[ScenarioResult] = []
  for candidate in self.candidates {
    if !frontier.contains(candidate) {
      result.push(candidate)
    }
  }
  result
}

///|
pub fn ScenarioPortfolio::frontier_ids(
  self : ScenarioPortfolio,
) -> Array[String] {
  let result : Array[String] = []
  for candidate in self.pareto_frontier() {
    result.push(candidate.substitution_id)
  }
  result
}

///|
pub fn ScenarioPortfolio::frontier_score(self : ScenarioPortfolio) -> Int {
  if self.candidates.length() == 0 {
    return 0
  }
  self.pareto_frontier().length() * 100 / self.candidates.length()
}

///|
pub fn ScenarioPortfolio::is_dominated(
  self : ScenarioPortfolio,
  substitution_id~ : String,
) -> Bool {
  match self.find(substitution_id) {
    Some(candidate) => self.dominated().contains(candidate)
    None => false
  }
}

///|
pub fn ScenarioPortfolio::non_dominated_savings(
  self : ScenarioPortfolio,
) -> Array[ScenarioResult] {
  let result : Array[ScenarioResult] = []
  for candidate in self.pareto_frontier() {
    if candidate.is_cost_saving() {
      result.push(candidate)
    }
  }
  result
}

///|
pub fn ScenarioPortfolio::frontier_render(self : ScenarioPortfolio) -> String {
  let builder = StringBuilder(size_hint=128)
  for candidate in self.pareto_frontier() {
    builder.write_string(candidate.substitution_id)
    builder.write_string(":")
    builder.write_string(candidate.rvc_basis_points.to_string())
    builder.write_string(":")
    builder.write_string(candidate.value_delta_units.to_string())
    builder.write_char('\n')
  }
  builder.to_string()
}
