///|
pub(all) struct CatalogValidationIssue {
  severity : String
  subject : String
  message : String
} derive(Debug, Eq)

///|
pub fn CatalogValidationIssue::new(
  severity~ : String,
  subject~ : String,
  message~ : String,
) -> CatalogValidationIssue {
  { severity, subject, message }
}

///|
pub fn CatalogValidationIssue::is_error(self : CatalogValidationIssue) -> Bool {
  self.severity == "error"
}

///|
pub fn CatalogValidationIssue::render(self : CatalogValidationIssue) -> String {
  self.severity + ":" + self.subject + ":" + self.message
}

///|
pub fn AgreementCatalog::validation_issues(
  self : AgreementCatalog,
) -> Array[CatalogValidationIssue] {
  let result : Array[CatalogValidationIssue] = []
  for entry in self.entries {
    if entry.agreement_id == "" {
      result.push(
        CatalogValidationIssue::new(
          severity="error",
          subject=entry.version,
          message="agreement id is empty",
        ),
      )
    }
    if entry.version == "" {
      result.push(
        CatalogValidationIssue::new(
          severity="error",
          subject=entry.agreement_id,
          message="version is empty",
        ),
      )
    }
    if entry.members.length() == 0 {
      result.push(
        CatalogValidationIssue::new(
          severity="error",
          subject=entry.agreement_id + "@" + entry.version,
          message="member region list is empty",
        ),
      )
    }
    if entry.rule_count() == 0 {
      result.push(
        CatalogValidationIssue::new(
          severity="warning",
          subject=entry.agreement_id + "@" + entry.version,
          message="rule set has no rules",
        ),
      )
    }
    for rule in entry.rules {
      if rule.id == "" || rule.kind == "" {
        result.push(
          CatalogValidationIssue::new(
            severity="error",
            subject=entry.version,
            message="rule id and kind are required",
          ),
        )
      }
      if rule.threshold_basis_points < 0 || rule.threshold_basis_points > 10000 {
        result.push(
          CatalogValidationIssue::new(
            severity="error",
            subject=rule.id,
            message="threshold is outside basis-point range",
          ),
        )
      }
    }
  }
  for agreement_id in self.agreement_ids() {
    if self.has_overlapping_dates(agreement_id~) {
      result.push(
        CatalogValidationIssue::new(
          severity="error",
          subject=agreement_id,
          message="effective dates overlap",
        ),
      )
    }
  }
  result
}

///|
pub fn AgreementCatalog::is_publishable(self : AgreementCatalog) -> Bool {
  for issue in self.validation_issues() {
    if issue.is_error() {
      return false
    }
  }
  self.entries.length() > 0
}

///|
pub fn AgreementCatalog::errors(
  self : AgreementCatalog,
) -> Array[CatalogValidationIssue] {
  let result : Array[CatalogValidationIssue] = []
  for issue in self.validation_issues() {
    if issue.is_error() {
      result.push(issue)
    }
  }
  result
}

///|
pub fn AgreementCatalog::warnings(
  self : AgreementCatalog,
) -> Array[CatalogValidationIssue] {
  let result : Array[CatalogValidationIssue] = []
  for issue in self.validation_issues() {
    if !issue.is_error() {
      result.push(issue)
    }
  }
  result
}

///|
pub fn AgreementCatalog::release_notes(
  self : AgreementCatalog,
) -> Array[String] {
  let result : Array[String] = []
  for issue in self.validation_issues() {
    result.push(issue.render())
  }
  if result.length() == 0 {
    result.push("catalog passed structural validation")
  }
  result
}

///|
pub fn RuleSet::has_duplicate_member(self : RuleSet) -> Bool {
  for i in 0..<self.members.length() {
    for j in (i + 1)..<self.members.length() {
      if self.members[i] == self.members[j] {
        return true
      }
    }
  }
  false
}

///|
pub fn RuleSet::has_duplicate_rule(self : RuleSet) -> Bool {
  for i in 0..<self.rules.length() {
    for j in (i + 1)..<self.rules.length() {
      if self.rules[i].id == self.rules[j].id {
        return true
      }
    }
  }
  false
}
