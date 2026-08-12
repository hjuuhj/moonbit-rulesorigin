///|
pub(all) enum RvcFormula {
  BuildDown
  BuildUp
} derive(Debug, Eq)

///|
pub(all) struct RvcRule {
  id : String
  formula : RvcFormula
  threshold_basis_points : Int
}

///|
pub fn RvcRule::new(
  id~ : String,
  formula~ : RvcFormula,
  threshold_basis_points~ : Int,
) -> RvcRule raise @core.InputError {
  if threshold_basis_points < 0 || threshold_basis_points > 10000 {
    raise @core.InputError::InvalidPercentage("{threshold_basis_points}")
  }
  {
    id: @core.validate_identifier(id, "rvc.id"),
    formula,
    threshold_basis_points,
  }
}

///|
pub fn RvcRule::passes(
  self : RvcRule,
  originating_units~ : Int,
  total_units~ : Int,
) -> Bool raise @core.InputError {
  if originating_units < 0 ||
    total_units <= 0 ||
    originating_units > total_units {
    raise @core.InputError::NegativeValue("rvc inputs")
  }
  let numerator = match self.formula {
    BuildDown => originating_units
    BuildUp => originating_units
  }
  numerator * 10000 / total_units >= self.threshold_basis_points
}
