///|
pub(all) struct PortfolioBand {
  label : String
  count : Int
  minimum : Int
  maximum : Int
} derive(Debug, Eq)

///|
pub fn ScenarioPortfolio::risk_bands(
  self : ScenarioPortfolio,
) -> Array[PortfolioBand] {
  let low : Array[ScenarioResult] = []
  let medium : Array[ScenarioResult] = []
  let high : Array[ScenarioResult] = []
  for candidate in self.candidates {
    if candidate.risk_score() < 30 {
      low.push(candidate)
    } else if candidate.risk_score() < 70 {
      medium.push(candidate)
    } else {
      high.push(candidate)
    }
  }
  [
    band_from_results("low", low),
    band_from_results("medium", medium),
    band_from_results("high", high),
  ]
}

///|
fn band_from_results(
  label : String,
  results : Array[ScenarioResult],
) -> PortfolioBand {
  if results.length() == 0 {
    return { label, count: 0, minimum: 0, maximum: 0 }
  }
  let mut minimum = results[0].risk_score()
  let mut maximum = minimum
  for candidate in results {
    if candidate.risk_score() < minimum {
      minimum = candidate.risk_score()
    }
    if candidate.risk_score() > maximum {
      maximum = candidate.risk_score()
    }
  }
  { label, count: results.length(), minimum, maximum }
}

///|
pub fn ScenarioPortfolio::cost_bands(
  self : ScenarioPortfolio,
) -> Array[PortfolioBand] {
  let savings : Array[ScenarioResult] = []
  let neutral : Array[ScenarioResult] = []
  let increases : Array[ScenarioResult] = []
  for candidate in self.candidates {
    if candidate.value_delta_units < 0 {
      savings.push(candidate)
    } else if candidate.value_delta_units == 0 {
      neutral.push(candidate)
    } else {
      increases.push(candidate)
    }
  }
  [
    cost_band_from_results("saving", savings),
    cost_band_from_results("neutral", neutral),
    cost_band_from_results("increase", increases),
  ]
}

///|
fn cost_band_from_results(
  label : String,
  results : Array[ScenarioResult],
) -> PortfolioBand {
  if results.length() == 0 {
    return { label, count: 0, minimum: 0, maximum: 0 }
  }
  let mut minimum = results[0].value_delta_units
  let mut maximum = minimum
  for candidate in results {
    if candidate.value_delta_units < minimum {
      minimum = candidate.value_delta_units
    }
    if candidate.value_delta_units > maximum {
      maximum = candidate.value_delta_units
    }
  }
  { label, count: results.length(), minimum, maximum }
}

///|
pub fn ScenarioPortfolio::qualified_frontier(
  self : ScenarioPortfolio,
) -> Array[ScenarioResult] {
  let result : Array[ScenarioResult] = []
  for candidate in self.pareto_frontier() {
    if candidate.qualified {
      result.push(candidate)
    }
  }
  result
}

///|
pub fn ScenarioPortfolio::average_rvc(self : ScenarioPortfolio) -> Int {
  if self.candidates.length() == 0 {
    return 0
  }
  let mut total = 0
  for candidate in self.candidates {
    total = total + candidate.rvc_basis_points
  }
  total / self.candidates.length()
}

///|
pub fn ScenarioPortfolio::average_cost_delta(self : ScenarioPortfolio) -> Int {
  if self.candidates.length() == 0 {
    return 0
  }
  let mut total = 0
  for candidate in self.candidates {
    total = total + candidate.value_delta_units
  }
  total / self.candidates.length()
}

///|
pub fn ScenarioPortfolio::status_matrix(
  self : ScenarioPortfolio,
) -> Array[(String, Int)] {
  let qualified = self.qualified().length()
  let not_qualified = self.candidates.length() - qualified
  [("qualified", qualified), ("not_qualified", not_qualified)]
}

///|
pub fn ScenarioPortfolio::analysis_lines(
  self : ScenarioPortfolio,
) -> Array[String] {
  let result : Array[String] = []
  for candidate in self.candidates {
    result.push(
      candidate.substitution_id +
      "=" +
      candidate.ranking_label() +
      ":rvc=" +
      candidate.rvc_basis_points.to_string() +
      ":risk=" +
      candidate.risk_score().to_string(),
    )
  }
  result
}
