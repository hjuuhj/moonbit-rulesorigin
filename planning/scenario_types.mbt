///|
pub(all) suberror ScenarioError {
  EmptyProduct(String)
  EmptyCandidate(String)
  NegativeTotal(String)
} derive(Debug, Eq)

///|
pub(all) struct Substitution {
  id : String
  material_id : String
  delta_value_units : Int
  origin : @core.OriginStatus
  region : String
  supplier : String
  lead_time_days : Int
  note : String
} derive(Debug, Eq)

///|
pub fn Substitution::new(
  id~ : String,
  material_id~ : String,
  delta_value_units~ : Int,
  origin~ : @core.OriginStatus,
  region~ : String,
  supplier~ : String,
  lead_time_days? : Int = 0,
  note? : String = "",
) -> Substitution {
  {
    id,
    material_id,
    delta_value_units,
    origin,
    region,
    supplier,
    lead_time_days,
    note,
  }
}

///|
pub fn Substitution::is_originating(self : Substitution) -> Bool {
  self.origin == @core.OriginStatus::Originating
}

///|
pub fn Substitution::is_unknown(self : Substitution) -> Bool {
  self.origin == @core.OriginStatus::Unknown
}

///|
pub fn Substitution::cost_direction(self : Substitution) -> String {
  if self.delta_value_units < 0 {
    "saving"
  } else if self.delta_value_units > 0 {
    "increase"
  } else {
    "neutral"
  }
}

///|
pub fn Substitution::risk_label(self : Substitution) -> String {
  match self.origin {
    @core.OriginStatus::Originating => "low"
    @core.OriginStatus::NonOriginating => "medium"
    @core.OriginStatus::Unknown => "high"
  }
}

///|
pub(all) struct Scenario {
  product_id : String
  product_value_units : Int
  originating_units : Int
  total_units : Int
  threshold_basis_points : Int
  target_region : String
  allowed_regions : Array[String]
  mut labels : Array[String]
} derive(Debug, Eq)

///|
pub fn Scenario::new(
  product_id~ : String,
  product_value_units~ : Int,
  originating_units~ : Int,
  total_units~ : Int,
  threshold_basis_points~ : Int,
  target_region~ : String,
  allowed_regions? : Array[String] = [],
) -> Scenario {
  {
    product_id,
    product_value_units,
    originating_units,
    total_units,
    threshold_basis_points,
    target_region,
    allowed_regions: allowed_regions.copy(),
    labels: [],
  }
}

///|
pub fn Scenario::with_label(self : Scenario, label : String) -> Scenario {
  self.labels.push(label)
  self
}

///|
pub fn Scenario::has_label(self : Scenario, label : String) -> Bool {
  self.labels.contains(label)
}

///|
pub fn Scenario::is_region_allowed(self : Scenario, region : String) -> Bool {
  if self.allowed_regions.length() == 0 {
    return region == self.target_region
  }
  self.allowed_regions.contains(region)
}

///|
pub fn Scenario::base_rvc(self : Scenario) -> Int {
  if self.total_units <= 0 {
    return 0
  }
  self.originating_units * 10000 / self.total_units
}

///|
pub fn Scenario::threshold_met(self : Scenario) -> Bool {
  self.base_rvc() >= self.threshold_basis_points
}

///|
pub(all) struct ScenarioResult {
  scenario_id : String
  substitution_id : String
  qualified : Bool
  rvc_basis_points : Int
  total_units : Int
  originating_units : Int
  value_delta_units : Int
  violations : Array[String]
  warnings : Array[String]
} derive(Debug, Eq)

///|
pub fn ScenarioResult::empty() -> ScenarioResult {
  {
    scenario_id: "",
    substitution_id: "",
    qualified: false,
    rvc_basis_points: 0,
    total_units: 0,
    originating_units: 0,
    value_delta_units: 0,
    violations: [],
    warnings: [],
  }
}

///|
pub fn ScenarioResult::invalid(
  scenario_id~ : String,
  substitution_id~ : String,
  message~ : String,
) -> ScenarioResult {
  {
    scenario_id,
    substitution_id,
    qualified: false,
    rvc_basis_points: 0,
    total_units: 0,
    originating_units: 0,
    value_delta_units: 0,
    violations: [message],
    warnings: [],
  }
}

///|
pub fn ScenarioResult::risk_score(self : ScenarioResult) -> Int {
  let mut score = self.violations.length() * 50 + self.warnings.length() * 10
  if !self.qualified {
    score = score + 25
  }
  if score > 100 {
    100
  } else {
    score
  }
}

///|
pub fn ScenarioResult::cost_score(self : ScenarioResult) -> Int {
  if self.value_delta_units < 0 {
    -self.value_delta_units
  } else {
    self.value_delta_units
  }
}
