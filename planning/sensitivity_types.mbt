///|
pub(all) enum ScenarioRank {
  QualifiedSaving
  QualifiedNeutral
  QualifiedIncrease
  Unqualified
  Insufficient
} derive(Debug, Eq)

///|
pub fn ScenarioResult::rank(self : ScenarioResult) -> ScenarioRank {
  if self.qualified {
    if self.value_delta_units < 0 {
      ScenarioRank::QualifiedSaving
    } else if self.value_delta_units == 0 {
      ScenarioRank::QualifiedNeutral
    } else {
      ScenarioRank::QualifiedIncrease
    }
  } else if self.violations.length() == 0 {
    ScenarioRank::Insufficient
  } else {
    ScenarioRank::Unqualified
  }
}

///|
pub(all) struct SensitivityAnalysis {
  base_product_id : String
  threshold_basis_points : Int
  mut reports : Array[ScenarioResult]
  policy : String
} derive(Debug, Eq)

///|
pub fn SensitivityAnalysis::new(
  base_product_id~ : String,
  threshold_basis_points~ : Int,
  policy? : String = "qualification-first",
) -> SensitivityAnalysis {
  { base_product_id, threshold_basis_points, reports: [], policy }
}

///|
pub fn SensitivityAnalysis::run(
  base~ : Scenario,
  substitutions~ : Array[Substitution],
) -> SensitivityAnalysis {
  let analysis = SensitivityAnalysis::new(
    base_product_id=base.product_id,
    threshold_basis_points=base.threshold_basis_points,
  )
  for result in base.apply_many(substitutions) {
    analysis.reports.push(result)
  }
  analysis.sort_reports()
  analysis
}

///|
pub fn SensitivityAnalysis::results(
  self : SensitivityAnalysis,
) -> Array[ScenarioResult] {
  self.reports.copy()
}

///|
pub fn SensitivityAnalysis::qualified_count(self : SensitivityAnalysis) -> Int {
  let mut result = 0
  for report in self.reports {
    if report.qualified {
      result = result + 1
    }
  }
  result
}

///|
pub fn SensitivityAnalysis::unqualified_count(
  self : SensitivityAnalysis,
) -> Int {
  self.reports.length() - self.qualified_count()
}

///|
pub fn SensitivityAnalysis::ranked_ids(
  self : SensitivityAnalysis,
) -> Array[String] {
  let result : Array[String] = []
  for report in self.reports {
    result.push(report.substitution_id)
  }
  result
}

///|
pub fn SensitivityAnalysis::best(self : SensitivityAnalysis) -> ScenarioResult {
  if self.reports.length() == 0 {
    return ScenarioResult::empty()
  }
  self.reports[0]
}
