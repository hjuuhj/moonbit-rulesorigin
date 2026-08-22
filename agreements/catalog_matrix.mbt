///|
pub fn AgreementCatalog::rule_coverage(
  self : AgreementCatalog,
  agreement_id~ : String,
  version~ : String,
  kind~ : String,
) -> Int {
  self.rules_for(agreement_id~, version~, kind~).length()
}

///|
pub fn AgreementCatalog::rule_ids_by_version(
  self : AgreementCatalog,
  agreement_id~ : String,
  versions~ : Array[String],
) -> Array[(String, Array[String])] {
  let result : Array[(String, Array[String])] = []
  for version in versions {
    match self.find(agreement_id~, version~) {
      Some(ruleset) => result.push((version, ruleset.rule_ids()))
      None => result.push((version, []))
    }
  }
  result
}

///|
pub fn AgreementCatalog::changed_rule_count(
  self : AgreementCatalog,
  agreement_id~ : String,
  left_version~ : String,
  right_version~ : String,
) -> Int {
  self.compare(agreement_id~, left_version~, right_version~).change_count()
}

///|
pub fn AgreementCatalog::stable_rule_ids(
  self : AgreementCatalog,
  agreement_id~ : String,
  left_version~ : String,
  right_version~ : String,
) -> Array[String] {
  let left = match self.find(agreement_id~, version=left_version) {
    Some(value) => value
    None => return []
  }
  let right = match self.find(agreement_id~, version=right_version) {
    Some(value) => value
    None => return []
  }
  let result : Array[String] = []
  for id in left.rule_ids() {
    if right.has_rule(id) {
      let before = left.rule(id)
      let after = right.rule(id)
      match before {
        Some(a) =>
          match after {
            Some(b) if a.same_as(b) => result.push(id)
            _ => ()
          }
        None => ()
      }
    }
  }
  result
}

///|
pub fn AgreementCatalog::member_matrix(
  self : AgreementCatalog,
  agreement_id~ : String,
  versions~ : Array[String],
) -> Array[(String, Array[String])] {
  let result : Array[(String, Array[String])] = []
  for version in versions {
    match self.find(agreement_id~, version~) {
      Some(ruleset) => result.push((version, ruleset.members.copy()))
      None => result.push((version, []))
    }
  }
  result
}

///|
pub fn RuleSet::has_any_rule_kind(
  self : RuleSet,
  kinds : Array[String],
) -> Bool {
  for kind in kinds {
    if self.rules_of_kind(kind~).length() > 0 {
      return true
    }
  }
  false
}

///|
pub fn RuleSet::has_all_rule_kinds(
  self : RuleSet,
  kinds : Array[String],
) -> Bool {
  for kind in kinds {
    if self.rules_of_kind(kind~).length() == 0 {
      return false
    }
  }
  true
}
