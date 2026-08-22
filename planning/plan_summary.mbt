///|
pub(all) struct PlanSummary {
  total_candidates : Int
  qualified_candidates : Int
  saving_candidates : Int
  average_risk : Int
  best_candidate : String
  messages : Array[String]
} derive(Debug, Eq)

///|
pub fn PlanSummary::from_analysis(
  analysis : SensitivityAnalysis,
) -> PlanSummary {
  let best = analysis.best()
  let messages : Array[String] = []
  for result in analysis.results() {
    messages.push(result.substitution_id + ":" + result.ranking_label())
  }
  {
    total_candidates: analysis.results().length(),
    qualified_candidates: analysis.qualified_count(),
    saving_candidates: analysis.saving_count(),
    average_risk: analysis.risk_average(),
    best_candidate: best.substitution_id,
    messages,
  }
}

///|
pub fn PlanSummary::is_promising(self : PlanSummary) -> Bool {
  self.qualified_candidates > 0 && self.average_risk < 50
}

///|
pub fn PlanSummary::render(self : PlanSummary) -> String {
  let builder = StringBuilder(size_hint=128)
  builder.write_string("candidates=")
  builder.write_string(self.total_candidates.to_string())
  builder.write_string(" qualified=")
  builder.write_string(self.qualified_candidates.to_string())
  builder.write_string(" best=")
  builder.write_string(self.best_candidate)
  builder.to_string()
}

///|
pub fn PlanSummary::recommendation(self : PlanSummary) -> String {
  if self.qualified_candidates == 0 {
    "no substitution preserves the configured origin threshold"
  } else if self.saving_candidates > 0 {
    "prefer the lowest-cost qualifying substitution"
  } else {
    "qualification is preserved but cost reduction was not found"
  }
}
