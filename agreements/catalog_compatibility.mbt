///|
pub(all) struct CompatibilityReport {
  agreement_id : String
  version : String
  compatible : Bool
  missing_members : Array[String]
  missing_rule_kinds : Array[String]
  extra_rule_kinds : Array[String]
  reason : String
} derive(Debug, Eq)

///|
pub fn AgreementCatalog::compatibility(
  self : AgreementCatalog,
  agreement_id~ : String,
  version~ : String,
  required_members~ : Array[String],
  required_rule_kinds~ : Array[String],
) -> CompatibilityReport {
  let ruleset = match self.find(agreement_id~, version~) {
    Some(value) => value
    None =>
      return {
        agreement_id,
        version,
        compatible: false,
        missing_members: required_members.copy(),
        missing_rule_kinds: required_rule_kinds.copy(),
        extra_rule_kinds: [],
        reason: "requested agreement version is not registered",
      }
  }
  let missing_members : Array[String] = []
  for required in required_members {
    if !ruleset.contains_member(required) {
      missing_members.push(required)
    }
  }
  let missing_rule_kinds : Array[String] = []
  for required_kind in required_rule_kinds {
    if ruleset.rules_of_kind(kind=required_kind).length() == 0 {
      missing_rule_kinds.push(required_kind)
    }
  }
  let extra_rule_kinds : Array[String] = []
  for pair in ruleset.kind_counts() {
    let (kind, _) = pair
    if !required_rule_kinds.contains(kind) {
      extra_rule_kinds.push(kind)
    }
  }
  let compatible = missing_members.length() == 0 &&
    missing_rule_kinds.length() == 0
  let reason = if compatible {
    "agreement satisfies requested capabilities"
  } else {
    "agreement is missing requested capabilities"
  }
  {
    agreement_id,
    version,
    compatible,
    missing_members,
    missing_rule_kinds,
    extra_rule_kinds,
    reason,
  }
}

///|
pub fn CompatibilityReport::message(self : CompatibilityReport) -> String {
  self.agreement_id + "@" + self.version + ": " + self.reason
}

///|
pub fn CompatibilityReport::missing_count(self : CompatibilityReport) -> Int {
  self.missing_members.length() + self.missing_rule_kinds.length()
}

///|
pub fn CompatibilityReport::has_extra_rules(self : CompatibilityReport) -> Bool {
  self.extra_rule_kinds.length() > 0
}

///|
pub fn AgreementCatalog::compatible_versions(
  self : AgreementCatalog,
  agreement_id~ : String,
  required_members~ : Array[String],
  required_rule_kinds~ : Array[String],
) -> Array[String] {
  let result : Array[String] = []
  for version in self.versions(agreement_id~) {
    if self.compatibility(
        agreement_id~,
        version~,
        required_members~,
        required_rule_kinds~,
      ).compatible {
      result.push(version)
    }
  }
  result
}
