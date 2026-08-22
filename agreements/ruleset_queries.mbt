///|
pub fn RuleSet::rules_of_kind(
  self : RuleSet,
  kind~ : String,
) -> Array[RuleDescriptor] {
  let result : Array[RuleDescriptor] = []
  for rule in self.rules {
    if rule.kind == kind {
      result.push(rule)
    }
  }
  result
}

///|
pub fn RuleSet::rules_with_threshold(
  self : RuleSet,
  minimum~ : Int,
) -> Array[RuleDescriptor] {
  let result : Array[RuleDescriptor] = []
  for rule in self.rules {
    if rule.threshold_basis_points >= minimum {
      result.push(rule)
    }
  }
  result
}

///|
pub fn RuleSet::has_region_requirement(self : RuleSet, region : String) -> Bool {
  for rule in self.rules {
    if rule.required_region == region {
      return true
    }
  }
  false
}

///|
pub fn RuleSet::exception_count(self : RuleSet) -> Int {
  let mut total = 0
  for rule in self.rules {
    total = total + rule.exceptions.length()
  }
  total
}

///|
pub fn RuleSet::kind_counts(self : RuleSet) -> Array[(String, Int)] {
  let kinds : Array[String] = []
  let counts : Array[Int] = []
  for rule in self.rules {
    let mut found = false
    for index, kind in kinds {
      if kind == rule.kind {
        counts[index] = counts[index] + 1
        found = true
      }
    }
    if !found {
      kinds.push(rule.kind)
      counts.push(1)
    }
  }
  let result : Array[(String, Int)] = []
  for index in 0..<kinds.length() {
    result.push((kinds[index], counts[index]))
  }
  result
}

///|
pub fn AgreementCatalog::rules_for(
  self : AgreementCatalog,
  agreement_id~ : String,
  version~ : String,
  kind~ : String,
) -> Array[RuleDescriptor] {
  match self.find(agreement_id~, version~) {
    Some(ruleset) => ruleset.rules_of_kind(kind~)
    None => []
  }
}

///|
pub fn AgreementCatalog::versions_after(
  self : AgreementCatalog,
  agreement_id~ : String,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries {
    if entry.agreement_id == agreement_id && entry.effective_date > date {
      result.push(entry.version)
    }
  }
  result
}

///|
pub fn AgreementCatalog::versions_before_or_on(
  self : AgreementCatalog,
  agreement_id~ : String,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries {
    if entry.agreement_id == agreement_id && entry.effective_date <= date {
      result.push(entry.version)
    }
  }
  result
}
