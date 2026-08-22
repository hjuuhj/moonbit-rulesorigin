///|
pub fn AuditReport::entries(self : AuditReport) -> Array[AuditEntry] {
  self.entries_list.copy()
}

///|
pub fn AuditReport::missing(self : AuditReport) -> Array[String] {
  self.missing_fields.copy()
}

///|
pub fn AuditReport::run_id(self : AuditReport) -> String {
  self.run_id
}

///|
pub fn AuditReport::status_label(self : AuditReport) -> String {
  self.decision_status
}

///|
pub fn AuditReport::generated_by(self : AuditReport) -> String {
  self.generated_by
}

///|
pub fn AuditReport::by_subject(
  self : AuditReport,
  subject : String,
) -> Array[AuditEntry] {
  let result : Array[AuditEntry] = []
  for entry in self.entries_list {
    if entry.subject == subject {
      result.push(entry)
    }
  }
  result
}

///|
pub fn AuditReport::by_rule(
  self : AuditReport,
  rule_id : String,
) -> Array[AuditEntry] {
  let result : Array[AuditEntry] = []
  for entry in self.entries_list {
    if entry.rule_id == rule_id {
      result.push(entry)
    }
  }
  result
}

///|
pub fn AuditReport::by_status(
  self : AuditReport,
  status : String,
) -> Array[AuditEntry] {
  let result : Array[AuditEntry] = []
  for entry in self.entries_list {
    if entry.status == status {
      result.push(entry)
    }
  }
  result
}

///|
pub fn AuditReport::status_count(self : AuditReport, status : String) -> Int {
  self.by_status(status).length()
}

///|
pub fn AuditReport::is_blocking(self : AuditReport) -> Bool {
  if self.decision_status == "not_qualified" ||
    self.decision_status == "insufficient_information" {
    return true
  }
  for entry in self.entries_list {
    if entry.is_blocking() {
      return true
    }
  }
  false
}

///|
pub fn AuditReport::has_unverified_evidence(self : AuditReport) -> Bool {
  for entry in self.entries_list {
    if !entry.has_evidence() {
      return true
    }
  }
  false
}
