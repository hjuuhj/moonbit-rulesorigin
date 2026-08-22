///|
pub fn AuditReport::missing_actions(self : AuditReport) -> Array[String] {
  let result : Array[String] = []
  for field in self.missing_fields {
    result.push("provide " + field)
  }
  for entry in self.entries_list {
    if entry.action != "" && entry.action != "none" {
      let action = entry.action + " for " + entry.rule_id
      if !result.contains(action) {
        result.push(action)
      }
    }
  }
  result
}

///|
pub fn AuditReport::blocking_entries(self : AuditReport) -> Array[AuditEntry] {
  let result : Array[AuditEntry] = []
  for entry in self.entries_list {
    if entry.is_blocking() {
      result.push(entry)
    }
  }
  result
}

///|
pub fn AuditReport::evidence_ids(self : AuditReport) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries_list {
    for evidence_id in entry.evidence_ids {
      if !result.contains(evidence_id) {
        result.push(evidence_id)
      }
    }
  }
  result
}

///|
pub fn AuditReport::subjects(self : AuditReport) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries_list {
    if !result.contains(entry.subject) {
      result.push(entry.subject)
    }
  }
  result
}

///|
pub fn AuditReport::rule_ids(self : AuditReport) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries_list {
    if !result.contains(entry.rule_id) {
      result.push(entry.rule_id)
    }
  }
  result
}

///|
pub fn AuditReport::quality_score(self : AuditReport) -> Int {
  if self.entries_list.length() == 0 {
    return 0
  }
  let passed = self.status_count("passed")
  passed * 100 / self.entries_list.length()
}
