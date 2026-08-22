///|
pub(all) struct PortfolioConstraint {
  id : String
  max_risk : Int?
  min_rvc : Int?
  max_cost_delta : Int?
  require_qualified : Bool
} derive(Debug, Eq)

///|
pub fn PortfolioConstraint::new(
  id~ : String,
  max_risk? : Int? = None,
  min_rvc? : Int? = None,
  max_cost_delta? : Int? = None,
  require_qualified? : Bool = true,
) -> PortfolioConstraint {
  { id, max_risk, min_rvc, max_cost_delta, require_qualified }
}

///|
pub fn PortfolioConstraint::accepts(
  self : PortfolioConstraint,
  candidate : ScenarioResult,
) -> Bool {
  if self.require_qualified && !candidate.qualified {
    return false
  }
  match self.max_risk {
    Some(value) if candidate.risk_score() > value => return false
    _ => ()
  }
  match self.min_rvc {
    Some(value) if candidate.rvc_basis_points < value => return false
    _ => ()
  }
  match self.max_cost_delta {
    Some(value) if candidate.value_delta_units > value => return false
    _ => ()
  }
  true
}

///|
pub fn ScenarioPortfolio::constrained(
  self : ScenarioPortfolio,
  constraint : PortfolioConstraint,
) -> Array[ScenarioResult] {
  let result : Array[ScenarioResult] = []
  for candidate in self.candidates {
    if constraint.accepts(candidate) {
      result.push(candidate)
    }
  }
  result
}

///|
pub fn ScenarioPortfolio::constraint_messages(
  self : ScenarioPortfolio,
  constraint : PortfolioConstraint,
) -> Array[String] {
  let result : Array[String] = []
  for candidate in self.candidates {
    if !constraint.accepts(candidate) {
      result.push(constraint.id + ":" + candidate.substitution_id)
    }
  }
  result
}
