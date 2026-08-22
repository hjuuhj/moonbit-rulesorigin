///|
fn rank_value(rank : ScenarioRank) -> Int {
  match rank {
    ScenarioRank::QualifiedSaving => 0
    ScenarioRank::QualifiedNeutral => 1
    ScenarioRank::QualifiedIncrease => 2
    ScenarioRank::Insufficient => 3
    ScenarioRank::Unqualified => 4
  }
}

///|
fn comes_before(left : ScenarioResult, right : ScenarioResult) -> Bool {
  let left_rank = rank_value(left.rank())
  let right_rank = rank_value(right.rank())
  if left_rank != right_rank {
    return left_rank < right_rank
  }
  if left.cost_score() != right.cost_score() {
    return left.cost_score() < right.cost_score()
  }
  left.substitution_id < right.substitution_id
}

///|
fn SensitivityAnalysis::sort_reports(self : SensitivityAnalysis) -> Unit {
  for i in 0..<self.reports.length() {
    for j in (i + 1)..<self.reports.length() {
      if comes_before(self.reports[j], self.reports[i]) {
        let value = self.reports[i]
        self.reports[i] = self.reports[j]
        self.reports[j] = value
      }
    }
  }
}

///|
pub fn SensitivityAnalysis::saving_count(self : SensitivityAnalysis) -> Int {
  let mut result = 0
  for report in self.reports {
    if report.is_cost_saving() {
      result = result + 1
    }
  }
  result
}

///|
pub fn SensitivityAnalysis::risk_average(self : SensitivityAnalysis) -> Int {
  if self.reports.length() == 0 {
    return 0
  }
  let mut total = 0
  for report in self.reports {
    total = total + report.risk_score()
  }
  total / self.reports.length()
}

///|
pub fn SensitivityAnalysis::results_with_status(
  self : SensitivityAnalysis,
  status~ : String,
) -> Array[ScenarioResult] {
  let result : Array[ScenarioResult] = []
  for report in self.reports {
    if report.status() == status {
      result.push(report)
    }
  }
  result
}

///|
pub fn SensitivityAnalysis::threshold_failures(
  self : SensitivityAnalysis,
) -> Array[String] {
  let result : Array[String] = []
  for report in self.reports {
    for violation in report.violations {
      if violation.contains("regional value") {
        result.push(report.substitution_id)
      }
    }
  }
  result
}
