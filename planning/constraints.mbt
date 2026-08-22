///|
pub(all) struct ScenarioConstraint {
  id : String
  description : String
  kind : String
  limit : Int
} derive(Debug, Eq)

///|
pub fn ScenarioConstraint::new(
  id~ : String,
  description~ : String,
  kind~ : String,
  limit~ : Int,
) -> ScenarioConstraint {
  { id, description, kind, limit }
}

///|
pub fn ScenarioConstraint::check(
  self : ScenarioConstraint,
  result : ScenarioResult,
) -> Bool {
  match self.kind {
    "max_lead_time" => result.value_delta_units <= self.limit
    "min_rvc" => result.rvc_basis_points >= self.limit
    "max_risk" => result.risk_score() <= self.limit
    _ => true
  }
}

///|
pub fn ScenarioConstraint::violation_message(
  self : ScenarioConstraint,
) -> String {
  self.id + ": " + self.description
}

///|
pub fn ScenarioResult::with_constraints(
  self : ScenarioResult,
  constraints : Array[ScenarioConstraint],
) -> Array[String] {
  let result : Array[String] = []
  for constraint in constraints {
    if !constraint.check(self) {
      result.push(constraint.violation_message())
    }
  }
  result
}
