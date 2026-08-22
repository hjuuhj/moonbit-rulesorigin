///|
pub(all) struct CatalogSnapshot {
  agreement_count : Int
  version_count : Int
  member_count : Int
  rule_count : Int
  rule_kind_count : Int
  earliest_date : String
  latest_date : String
  fingerprint : String
} derive(Debug, Eq)

///|
pub fn CatalogSnapshot::is_consistent(self : CatalogSnapshot) -> Bool {
  self.agreement_count >= 0 &&
  self.version_count >= self.agreement_count &&
  self.member_count >= 0 &&
  self.rule_count >= 0 &&
  self.rule_kind_count >= 0
}

///|
pub fn CatalogSnapshot::label(self : CatalogSnapshot) -> String {
  "agreements=" +
  self.agreement_count.to_string() +
  ";versions=" +
  self.version_count.to_string() +
  ";members=" +
  self.member_count.to_string() +
  ";rules=" +
  self.rule_count.to_string()
}

///|
pub fn CatalogSnapshot::date_span(self : CatalogSnapshot) -> String {
  if self.earliest_date == "" {
    "empty"
  } else {
    self.earliest_date + ".." + self.latest_date
  }
}

///|
pub fn CatalogSnapshot::is_empty(self : CatalogSnapshot) -> Bool {
  self.version_count == 0
}

///|
fn catalog_fingerprint(entries : Array[RuleSet]) -> String {
  let result : StringBuilder = StringBuilder::new()
  for entry in entries {
    result.write_string(entry.agreement_id)
    result.write_string("@")
    result.write_string(entry.version)
    result.write_string("#")
    result.write_string(entry.effective_date)
    for rule in entry.rules {
      result.write_string("|")
      result.write_string(rule.id)
      result.write_string(":")
      result.write_string(rule.kind)
      result.write_string(":")
      result.write_string(rule.threshold_basis_points.to_string())
    }
    result.write_string(";")
  }
  result.to_string()
}

///|
pub fn AgreementCatalog::snapshot(self : AgreementCatalog) -> CatalogSnapshot {
  let entries = self.entries.copy()
  let members : Array[String] = []
  let kinds : Array[String] = []
  let mut earliest = ""
  let mut latest = ""
  let mut rules = 0
  for entry in entries {
    if earliest == "" || entry.effective_date < earliest {
      earliest = entry.effective_date
    }
    if latest == "" || entry.effective_date > latest {
      latest = entry.effective_date
    }
    rules = rules + entry.rules.length()
    for region_name in entry.members {
      if !members.contains(region_name) {
        members.push(region_name)
      }
    }
    for rule in entry.rules {
      if !kinds.contains(rule.kind) {
        kinds.push(rule.kind)
      }
    }
  }
  {
    agreement_count: self.agreement_ids().length(),
    version_count: entries.length(),
    member_count: members.length(),
    rule_count: rules,
    rule_kind_count: kinds.length(),
    earliest_date: earliest,
    latest_date: latest,
    fingerprint: catalog_fingerprint(entries),
  }
}

///|
pub fn AgreementCatalog::semantic_fingerprint(
  self : AgreementCatalog,
) -> String {
  catalog_fingerprint(self.entries.copy())
}

///|
pub fn AgreementCatalog::catalog_member_union(
  self : AgreementCatalog,
) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries {
    for region_name in entry.members {
      if !result.contains(region_name) {
        result.push(region_name)
      }
    }
  }
  result
}

///|
pub fn AgreementCatalog::rule_kind_union(
  self : AgreementCatalog,
) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries {
    for rule in entry.rules {
      if !result.contains(rule.kind) {
        result.push(rule.kind)
      }
    }
  }
  result
}

///|
pub fn AgreementCatalog::versions_with_member(
  self : AgreementCatalog,
  region_name : String,
) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries {
    if entry.members.contains(region_name) {
      result.push(entry.version)
    }
  }
  result
}

///|
pub fn AgreementCatalog::versions_with_rule_kind(
  self : AgreementCatalog,
  kind : String,
) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries {
    if entry.has_any_rule_kind([kind]) {
      result.push(entry.version)
    }
  }
  result
}

///|
pub fn AgreementCatalog::snapshot_lines(
  self : AgreementCatalog,
) -> Array[String] {
  let snapshot = self.snapshot()
  [
    snapshot.label(),
    "dates=" + snapshot.date_span(),
    "rule_kinds=" + snapshot.rule_kind_count.to_string(),
    "fingerprint=" + snapshot.fingerprint,
  ]
}
