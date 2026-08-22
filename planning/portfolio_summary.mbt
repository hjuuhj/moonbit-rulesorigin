///|
pub fn ScenarioPortfolio::summary(self : ScenarioPortfolio) -> PortfolioSummary {
  if self.candidates.length() == 0 {
    return {
      portfolio_id: self.id,
      candidate_count: 0,
      qualified_count: 0,
      saving_count: 0,
      average_risk: 0,
      minimum_cost_delta: 0,
      maximum_rvc: 0,
    }
  }
  let qualified = self.qualified()
  let mut risk = 0
  let mut saving = 0
  let mut minimum_cost = self.candidates[0].value_delta_units
  let mut maximum_rvc = self.candidates[0].rvc_basis_points
  for candidate in self.candidates {
    risk = risk + candidate.risk_score()
    if candidate.is_cost_saving() {
      saving = saving + 1
    }
    if candidate.value_delta_units < minimum_cost {
      minimum_cost = candidate.value_delta_units
    }
    if candidate.rvc_basis_points > maximum_rvc {
      maximum_rvc = candidate.rvc_basis_points
    }
  }
  {
    portfolio_id: self.id,
    candidate_count: self.candidates.length(),
    qualified_count: qualified.length(),
    saving_count: saving,
    average_risk: risk / self.candidates.length(),
    minimum_cost_delta: minimum_cost,
    maximum_rvc,
  }
}

///|
pub fn PortfolioSummary::is_empty(self : PortfolioSummary) -> Bool {
  self.candidate_count == 0
}

///|
pub fn PortfolioSummary::qualification_rate(self : PortfolioSummary) -> Int {
  if self.candidate_count == 0 {
    0
  } else {
    self.qualified_count * 100 / self.candidate_count
  }
}

///|
pub fn PortfolioSummary::recommendation(self : PortfolioSummary) -> String {
  if self.qualified_count == 0 {
    "retain current sourcing and collect more evidence"
  } else if self.saving_count > 0 {
    "review the best qualifying saving candidate"
  } else {
    "review the lowest-risk qualifying candidate"
  }
}

///|
pub fn PortfolioSummary::render(self : PortfolioSummary) -> String {
  "portfolio=" +
  self.portfolio_id +
  " candidates=" +
  self.candidate_count.to_string() +
  " qualified=" +
  self.qualified_count.to_string() +
  " risk=" +
  self.average_risk.to_string()
}
