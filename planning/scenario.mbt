///|
pub fn Scenario::apply(
  self : Scenario,
  substitution : Substitution,
) -> ScenarioResult raise ScenarioError {
  if self.product_id == "" {
    raise ScenarioError::EmptyProduct(self.product_id)
  }
  if substitution.id == "" || substitution.material_id == "" {
    raise ScenarioError::EmptyCandidate(substitution.id)
  }
  let new_total = self.total_units + substitution.delta_value_units
  let mut new_originating = self.originating_units
  if substitution.is_originating() {
    new_originating = new_originating + substitution.delta_value_units
  }
  if new_originating < 0 {
    new_originating = 0
  }
  let violations : Array[String] = []
  let warnings : Array[String] = []
  if new_total <= 0 {
    violations.push("total value must remain positive")
  }
  let rvc = if new_total <= 0 { 0 } else { new_originating * 10000 / new_total }
  if new_total > 0 && rvc < self.threshold_basis_points {
    violations.push("regional value content is below threshold")
  }
  if !self.is_region_allowed(substitution.region) {
    violations.push("supplier region is outside target policy")
  }
  if substitution.is_unknown() {
    violations.push("candidate origin is unknown")
  }
  if substitution.lead_time_days > 30 {
    warnings.push("candidate lead time exceeds 30 days")
  }
  if substitution.supplier == "" {
    warnings.push("candidate supplier is not named")
  }
  {
    scenario_id: self.product_id,
    substitution_id: substitution.id,
    qualified: violations.length() == 0,
    rvc_basis_points: rvc,
    total_units: new_total,
    originating_units: new_originating,
    value_delta_units: substitution.delta_value_units,
    violations,
    warnings,
  }
}

///|
pub fn Scenario::apply_many(
  self : Scenario,
  substitutions : Array[Substitution],
) -> Array[ScenarioResult] {
  let results : Array[ScenarioResult] = []
  for substitution in substitutions {
    try results.push(self.apply(substitution)) catch {
      _ => results.push(ScenarioResult::empty())
    } noraise {
      _ => ()
    }
  }
  results
}

///|
pub fn ScenarioResult::is_cost_saving(self : ScenarioResult) -> Bool {
  self.value_delta_units < 0
}

///|
pub fn ScenarioResult::has_warning(self : ScenarioResult) -> Bool {
  self.warnings.length() > 0
}

///|
pub fn ScenarioResult::has_violation(self : ScenarioResult) -> Bool {
  self.violations.length() > 0
}

///|
pub fn ScenarioResult::status(self : ScenarioResult) -> String {
  if self.qualified {
    "qualified"
  } else if self.violations.length() == 0 {
    "insufficient_information"
  } else {
    "not_qualified"
  }
}
