///|
pub fn SensitivityAnalysis::top(
  self : SensitivityAnalysis,
  limit~ : Int,
) -> Array[ScenarioResult] {
  let result : Array[ScenarioResult] = []
  let maximum = if limit < 0 { 0 } else { limit }
  for index in 0..<self.reports.length() {
    if index >= maximum {
      break
    }
    result.push(self.reports[index])
  }
  result
}

///|
pub fn SensitivityAnalysis::bottom(
  self : SensitivityAnalysis,
  limit~ : Int,
) -> Array[ScenarioResult] {
  let result : Array[ScenarioResult] = []
  let maximum = if limit < 0 { 0 } else { limit }
  let start = if self.reports.length() > maximum {
    self.reports.length() - maximum
  } else {
    0
  }
  for index in start..<self.reports.length() {
    result.push(self.reports[index])
  }
  result
}

///|
pub fn ScenarioResult::ranking_label(self : ScenarioResult) -> String {
  match self.rank() {
    ScenarioRank::QualifiedSaving => "qualified-saving"
    ScenarioRank::QualifiedNeutral => "qualified-neutral"
    ScenarioRank::QualifiedIncrease => "qualified-increase"
    ScenarioRank::Unqualified => "unqualified"
    ScenarioRank::Insufficient => "insufficient"
  }
}

///|
pub fn ScenarioResult::explanation(self : ScenarioResult) -> String {
  if self.qualified {
    "candidate preserves qualification at " +
    self.rvc_basis_points.to_string() +
    " bp"
  } else if self.violations.length() > 0 {
    self.violations[0]
  } else {
    "candidate requires more information"
  }
}
