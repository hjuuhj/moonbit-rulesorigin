///|
pub(all) struct ProcessingRule {
  id : String
  required_kinds : Array[String]
  required_region : String
}

///|
pub fn ProcessingRule::new(
  id~ : String,
  required_kinds~ : Array[String],
  required_region~ : String,
) -> ProcessingRule raise @core.InputError {
  {
    id: @core.validate_identifier(id, "processing.id"),
    required_kinds,
    required_region,
  }
}

///|
pub(all) struct MinimalProcessingRule {
  id : String
  forbidden_kinds : Array[String]
}

///|
pub fn MinimalProcessingRule::new(
  id~ : String,
  forbidden_kinds~ : Array[String],
) -> MinimalProcessingRule raise @core.InputError {
  {
    id: @core.validate_identifier(id, "minimal_processing.id"),
    forbidden_kinds,
  }
}

///|
pub fn ProcessingRule::matches(
  self : ProcessingRule,
  steps : Array[@core.ProcessStep],
) -> Bool {
  let seen : Map[String, Bool] = Default::default()
  for step in steps {
    if step.country == self.required_region {
      seen[step.kind] = true
    }
  }
  for required in self.required_kinds {
    if !seen.contains(required) {
      return false
    }
  }
  true
}

///|
pub fn MinimalProcessingRule::matches(
  self : MinimalProcessingRule,
  steps : Array[@core.ProcessStep],
) -> Bool {
  for step in steps {
    for forbidden in self.forbidden_kinds {
      if step.kind == forbidden {
        return true
      }
    }
  }
  false
}

///|
pub(all) enum OriginRule {
  CompleteAcquisition(String)
  TariffShift(TariffShiftRule)
  RegionalValueContent(RvcRule)
  Processing(ProcessingRule)
  MinimalProcessing(MinimalProcessingRule)
}
