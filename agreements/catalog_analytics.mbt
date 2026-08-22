///|
pub(all) struct RuleKindSummary {
  kind : String
  versions_present : Int
  total_rules : Int
  minimum_threshold : Int
  maximum_threshold : Int
} derive(Debug, Eq)

///|
pub fn AgreementCatalog::rule_kind_summary(
  self : AgreementCatalog,
  agreement_id~ : String,
  kind~ : String,
) -> RuleKindSummary {
  let mut versions = 0
  let mut total = 0
  let mut minimum = 10000
  let mut maximum = 0
  for entry in self.entries {
    if entry.agreement_id == agreement_id {
      let rules = entry.rules_of_kind(kind~)
      if rules.length() > 0 {
        versions = versions + 1
      }
      for rule in rules {
        total = total + 1
        if rule.threshold_basis_points < minimum {
          minimum = rule.threshold_basis_points
        }
        if rule.threshold_basis_points > maximum {
          maximum = rule.threshold_basis_points
        }
      }
    }
  }
  if total == 0 {
    minimum = 0
  }
  {
    kind,
    versions_present: versions,
    total_rules: total,
    minimum_threshold: minimum,
    maximum_threshold: maximum,
  }
}

///|
pub fn RuleKindSummary::threshold_span(self : RuleKindSummary) -> Int {
  self.maximum_threshold - self.minimum_threshold
}

///|
pub fn RuleKindSummary::is_stable(self : RuleKindSummary) -> Bool {
  self.total_rules > 0 && self.threshold_span() == 0
}

///|
pub fn AgreementCatalog::all_rule_kinds(
  self : AgreementCatalog,
  agreement_id~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries {
    if entry.agreement_id == agreement_id {
      for pair in entry.kind_counts() {
        let (kind, _) = pair
        if !result.contains(kind) {
          result.push(kind)
        }
      }
    }
  }
  result
}

///|
pub fn AgreementCatalog::member_union(
  self : AgreementCatalog,
  agreement_id~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries {
    if entry.agreement_id == agreement_id {
      for region in entry.members {
        if !result.contains(region) {
          result.push(region)
        }
      }
    }
  }
  result
}

///|
pub fn AgreementCatalog::member_intersection(
  self : AgreementCatalog,
  agreement_id~ : String,
) -> Array[String] {
  let entries : Array[RuleSet] = []
  for entry in self.entries {
    if entry.agreement_id == agreement_id {
      entries.push(entry)
    }
  }
  if entries.length() == 0 {
    return []
  }
  let result = entries[0].members.copy()
  for region in result.copy() {
    let mut keep = true
    for entry in entries[1:] {
      if !entry.members.contains(region) {
        keep = false
      }
    }
    if !keep {
      let kept : Array[String] = []
      for candidate in result {
        if candidate != region {
          kept.push(candidate)
        }
      }
      result.clear()
      for candidate in kept {
        result.push(candidate)
      }
    }
  }
  result
}

///|
pub fn AgreementCatalog::version_chain(
  self : AgreementCatalog,
  agreement_id~ : String,
) -> Array[String] {
  let result : Array[String] = []
  let remaining = self.entries.filter(fn(entry) {
    entry.agreement_id == agreement_id
  })
  for _ in 0..<remaining.length() {
    let mut next : RuleSet? = None
    for entry in remaining {
      if !result.contains(entry.version) &&
        (next is None || entry.effective_date < next.unwrap().effective_date) {
        next = Some(entry)
      }
    }
    match next {
      Some(entry) => result.push(entry.version)
      None => break
    }
  }
  result
}

///|
pub fn AgreementCatalog::rule_change_summary(
  self : AgreementCatalog,
  agreement_id~ : String,
) -> Array[String] {
  let chain = self.version_chain(agreement_id~)
  let result : Array[String] = []
  for index in 1..<chain.length() {
    let diff = self.compare(
      agreement_id~,
      left_version=chain[index - 1],
      right_version=chain[index],
    )
    result.push(
      chain[index - 1] +
      "->" +
      chain[index] +
      ":" +
      diff.change_count().to_string(),
    )
  }
  result
}

///|
pub fn RuleSet::region_policy_label(self : RuleSet) -> String {
  if self.members.length() == 0 {
    "unconfigured"
  } else if self.members.length() == 1 {
    "single-region"
  } else {
    "multi-region"
  }
}

///|
pub fn RuleSet::rule_profile(self : RuleSet) -> String {
  let kinds = self.kind_counts()
  let result : Array[String] = []
  for pair in kinds {
    let (kind, count) = pair
    result.push(kind + "=" + count.to_string())
  }
  result.join(",")
}
