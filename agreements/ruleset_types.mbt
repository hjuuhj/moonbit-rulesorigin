///|
pub(all) suberror CatalogError {
  DuplicateVersion(String)
  DuplicateRule(String)
  MissingVersion(String)
  InvalidDate(String)
  InvalidRule(String)
  EmptyAgreement(String)
} derive(Debug, Eq)

///|
pub(all) struct RuleDescriptor {
  id : String
  kind : String
  threshold_basis_points : Int
  formula : String
  required_kinds : Array[String]
  required_region : String
  forbidden_kinds : Array[String]
  exceptions : Array[String]
} derive(Debug, Eq)

///|
pub fn RuleDescriptor::new(
  id~ : String,
  kind~ : String,
  threshold_basis_points? : Int = 0,
  formula? : String = "none",
  required_kinds? : Array[String] = [],
  required_region? : String = "",
  forbidden_kinds? : Array[String] = [],
  exceptions? : Array[String] = [],
) -> RuleDescriptor raise CatalogError {
  if id == "" || kind == "" {
    raise CatalogError::InvalidRule(id + ":" + kind)
  }
  if threshold_basis_points < 0 || threshold_basis_points > 10000 {
    raise CatalogError::InvalidRule(id + ":threshold")
  }
  {
    id,
    kind,
    threshold_basis_points,
    formula,
    required_kinds: required_kinds.copy(),
    required_region,
    forbidden_kinds: forbidden_kinds.copy(),
    exceptions: exceptions.copy(),
  }
}

///|
pub fn RuleDescriptor::same_as(
  self : RuleDescriptor,
  other : RuleDescriptor,
) -> Bool {
  self.id == other.id &&
  self.kind == other.kind &&
  self.threshold_basis_points == other.threshold_basis_points &&
  self.formula == other.formula &&
  self.required_kinds == other.required_kinds &&
  self.required_region == other.required_region &&
  self.forbidden_kinds == other.forbidden_kinds &&
  self.exceptions == other.exceptions
}

///|
pub(all) struct RuleSet {
  agreement_id : String
  version : String
  effective_date : String
  members : Array[String]
  mut rules : Array[RuleDescriptor]
  note : String
} derive(Debug, Eq)

///|
pub fn RuleSet::new(
  agreement_id~ : String,
  version~ : String,
  effective_date~ : String,
  members~ : Array[String],
  note? : String = "",
) -> RuleSet {
  {
    agreement_id,
    version,
    effective_date,
    members: members.copy(),
    rules: [],
    note,
  }
}

///|
pub fn RuleSet::empty() -> RuleSet {
  RuleSet::new(agreement_id="", version="", effective_date="", members=[])
}

///|
pub fn RuleSet::add_rule(
  self : RuleSet,
  rule : RuleDescriptor,
) -> Unit raise CatalogError {
  for existing in self.rules {
    if existing.id == rule.id {
      raise CatalogError::DuplicateRule(rule.id)
    }
  }
  self.rules.push(rule)
}

///|
pub fn RuleSet::rule(self : RuleSet, id : String) -> RuleDescriptor? {
  for rule in self.rules {
    if rule.id == id {
      return Some(rule)
    }
  }
  None
}

///|
pub fn RuleSet::has_rule(self : RuleSet, id : String) -> Bool {
  self.rule(id) is Some(_)
}

///|
pub fn RuleSet::rule_ids(self : RuleSet) -> Array[String] {
  let result : Array[String] = []
  for rule in self.rules {
    result.push(rule.id)
  }
  result
}

///|
pub fn RuleSet::rule_count(self : RuleSet) -> Int {
  self.rules.length()
}

///|
pub fn RuleSet::contains_member(self : RuleSet, region : String) -> Bool {
  self.members.contains(region)
}

///|
pub fn RuleSet::member_count(self : RuleSet) -> Int {
  self.members.length()
}
