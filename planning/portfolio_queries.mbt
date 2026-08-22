///|
pub fn ScenarioPortfolio::best_saving(
  self : ScenarioPortfolio,
) -> ScenarioResult {
  let qualified = self.qualified()
  if qualified.length() == 0 {
    return ScenarioResult::empty()
  }
  let mut best = qualified[0]
  for candidate in qualified[1:] {
    if candidate.value_delta_units < best.value_delta_units ||
      (
        candidate.value_delta_units == best.value_delta_units &&
        candidate.substitution_id < best.substitution_id
      ) {
      best = candidate
    }
  }
  best
}

///|
pub fn ScenarioPortfolio::best_rvc(self : ScenarioPortfolio) -> ScenarioResult {
  if self.candidates.length() == 0 {
    return ScenarioResult::empty()
  }
  let mut best = self.candidates[0]
  for candidate in self.candidates[1:] {
    if candidate.rvc_basis_points > best.rvc_basis_points ||
      (
        candidate.rvc_basis_points == best.rvc_basis_points &&
        candidate.substitution_id < best.substitution_id
      ) {
      best = candidate
    }
  }
  best
}

///|
pub fn ScenarioPortfolio::lowest_risk(
  self : ScenarioPortfolio,
) -> ScenarioResult {
  if self.candidates.length() == 0 {
    return ScenarioResult::empty()
  }
  let mut best = self.candidates[0]
  for candidate in self.candidates[1:] {
    if candidate.risk_score() < best.risk_score() ||
      (
        candidate.risk_score() == best.risk_score() &&
        candidate.substitution_id < best.substitution_id
      ) {
      best = candidate
    }
  }
  best
}

///|
pub fn ScenarioPortfolio::within_risk(
  self : ScenarioPortfolio,
  maximum~ : Int,
) -> Array[ScenarioResult] {
  let result : Array[ScenarioResult] = []
  for candidate in self.candidates {
    if candidate.risk_score() <= maximum {
      result.push(candidate)
    }
  }
  result
}

///|
pub fn ScenarioPortfolio::within_cost(
  self : ScenarioPortfolio,
  maximum_delta~ : Int,
) -> Array[ScenarioResult] {
  let result : Array[ScenarioResult] = []
  for candidate in self.candidates {
    if candidate.value_delta_units <= maximum_delta {
      result.push(candidate)
    }
  }
  result
}

///|
pub fn ScenarioPortfolio::with_rvc_at_least(
  self : ScenarioPortfolio,
  minimum~ : Int,
) -> Array[ScenarioResult] {
  let result : Array[ScenarioResult] = []
  for candidate in self.candidates {
    if candidate.rvc_basis_points >= minimum {
      result.push(candidate)
    }
  }
  result
}

///|
pub fn ScenarioPortfolio::find(
  self : ScenarioPortfolio,
  substitution_id : String,
) -> ScenarioResult? {
  for candidate in self.candidates {
    if candidate.substitution_id == substitution_id {
      return Some(candidate)
    }
  }
  None
}
