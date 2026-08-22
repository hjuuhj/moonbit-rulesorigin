///|
pub(all) struct ReleaseCheck {
  id : String
  passed : Bool
  severity : String
  message : String
} derive(Debug, Eq)

///|
pub fn ReleaseCheck::new(
  id~ : String,
  passed~ : Bool,
  severity~ : String,
  message~ : String,
) -> ReleaseCheck {
  { id, passed, severity, message }
}

///|
pub fn ReleaseCheck::label(self : ReleaseCheck) -> String {
  let state = if self.passed { "pass" } else { self.severity }
  self.id + "=" + state
}

///|
pub fn ReleaseCheck::action(self : ReleaseCheck) -> String {
  if self.passed {
    "none"
  } else {
    "fix:" + self.id
  }
}

///|
pub(all) struct ReleasePlan {
  agreement_id : String
  latest_version : String
  effective_date : String
  checks : Array[ReleaseCheck]
  notes : Array[String]
} derive(Debug, Eq)

///|
pub fn ReleasePlan::is_ready(self : ReleasePlan) -> Bool {
  if self.latest_version == "" {
    return false
  }
  for check in self.checks {
    if !check.passed {
      return false
    }
  }
  true
}

///|
pub fn ReleasePlan::failed_checks(self : ReleasePlan) -> Array[ReleaseCheck] {
  let result : Array[ReleaseCheck] = []
  for check in self.checks {
    if !check.passed {
      result.push(check)
    }
  }
  result
}

///|
pub fn ReleasePlan::passed_count(self : ReleasePlan) -> Int {
  let mut count = 0
  for check in self.checks {
    if check.passed {
      count = count + 1
    }
  }
  count
}

///|
pub fn ReleasePlan::action_lines(self : ReleasePlan) -> Array[String] {
  let result : Array[String] = []
  if self.is_ready() {
    result.push("publish:" + self.agreement_id + "@" + self.latest_version)
  } else {
    for check in self.failed_checks() {
      result.push(check.action())
    }
  }
  for note in self.notes {
    result.push("note:" + note)
  }
  result
}

///|
pub fn ReleasePlan::summary(self : ReleasePlan) -> String {
  self.agreement_id +
  "@" +
  self.latest_version +
  " effective=" +
  self.effective_date +
  " checks=" +
  self.passed_count().to_string() +
  "/" +
  self.checks.length().to_string() +
  " ready=" +
  self.is_ready().to_string()
}

///|
pub fn ReleasePlan::check_labels(self : ReleasePlan) -> Array[String] {
  let result : Array[String] = []
  for check in self.checks {
    result.push(check.label())
  }
  result
}

///|
pub fn ReleasePlan::has_severity(self : ReleasePlan, severity : String) -> Bool {
  for check in self.checks {
    if !check.passed && check.severity == severity {
      return true
    }
  }
  false
}

///|
pub fn AgreementCatalog::release_plan(
  self : AgreementCatalog,
  agreement_id~ : String,
) -> ReleasePlan {
  let latest = self.latest(agreement_id~)
  let checks : Array[ReleaseCheck] = []
  let notes : Array[String] = []
  let has_version = latest.version != ""
  checks.push(
    ReleaseCheck::new(
      id="version",
      passed=has_version,
      severity="error",
      message=if has_version {
        "latest version selected"
      } else {
        "agreement has no version"
      },
    ),
  )
  let has_members = latest.members.length() > 0
  checks.push(
    ReleaseCheck::new(
      id="members",
      passed=has_members,
      severity="error",
      message=if has_members {
        "member coverage declared"
      } else {
        "member coverage is empty"
      },
    ),
  )
  let has_rules = latest.rules.length() > 0
  checks.push(
    ReleaseCheck::new(
      id="rules",
      passed=has_rules,
      severity="error",
      message=if has_rules { "rules are present" } else { "rule set is empty" },
    ),
  )
  for issue in self.validation_issues() {
    if issue.severity == "warning" {
      notes.push(issue.message)
    }
  }
  {
    agreement_id,
    latest_version: latest.version,
    effective_date: latest.effective_date,
    checks,
    notes,
  }
}

///|
pub fn AgreementCatalog::release_plans(
  self : AgreementCatalog,
) -> Array[ReleasePlan] {
  let result : Array[ReleasePlan] = []
  for agreement_id in self.agreement_ids() {
    result.push(self.release_plan(agreement_id~))
  }
  result
}

///|
pub fn AgreementCatalog::publishable_ids(
  self : AgreementCatalog,
) -> Array[String] {
  let result : Array[String] = []
  for plan in self.release_plans() {
    if plan.is_ready() {
      result.push(plan.agreement_id)
    }
  }
  result
}

///|
pub fn AgreementCatalog::release_summary(self : AgreementCatalog) -> String {
  let plans = self.release_plans()
  let mut ready = 0
  for plan in plans {
    if plan.is_ready() {
      ready = ready + 1
    }
  }
  "release-plans=" + plans.length().to_string() + ";ready=" + ready.to_string()
}
