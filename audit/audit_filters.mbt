///|
pub fn AuditReport::with_tag(
  self : AuditReport,
  tag : String,
) -> Array[AuditEntry] {
  let result : Array[AuditEntry] = []
  for entry in self.entries_list {
    if entry.tags.contains(tag) {
      result.push(entry)
    }
  }
  result
}

///|
pub fn AuditReport::verified_entries(self : AuditReport) -> Array[AuditEntry] {
  let result : Array[AuditEntry] = []
  for entry in self.entries_list {
    if entry.evidence_ids.length() > 0 {
      result.push(entry)
    }
  }
  result
}

///|
pub fn AuditReport::unverified_entries(self : AuditReport) -> Array[AuditEntry] {
  let result : Array[AuditEntry] = []
  for entry in self.entries_list {
    if entry.evidence_ids.length() == 0 {
      result.push(entry)
    }
  }
  result
}

///|
pub fn AuditReport::failed_rule_ids(self : AuditReport) -> Array[String] {
  let result : Array[String] = []
  for entry in self.by_status("failed") {
    result.push(entry.rule_id)
  }
  result
}

///|
pub fn AuditReport::missing_rule_ids(self : AuditReport) -> Array[String] {
  let result : Array[String] = []
  for entry in self.by_status("missing") {
    result.push(entry.rule_id)
  }
  result
}

///|
pub fn AuditReport::passed_rule_ids(self : AuditReport) -> Array[String] {
  let result : Array[String] = []
  for entry in self.by_status("passed") {
    result.push(entry.rule_id)
  }
  result
}
