///|
pub fn AuditReport::merge(
  self : AuditReport,
  other : AuditReport,
) -> AuditReport {
  let entries = self.entries_list.copy()
  for entry in other.entries_list {
    entries.push(entry)
  }
  let missing = self.missing_fields.copy()
  for field in other.missing_fields {
    if !missing.contains(field) {
      missing.push(field)
    }
  }
  AuditReport::new(
    run_id=self.run_id + "+" + other.run_id,
    decision_status=if self.is_blocking() || other.is_blocking() {
      "not_qualified"
    } else {
      "qualified"
    },
    entries~,
    missing~,
    generated_by="merge",
  )
}

///|
pub fn AuditReport::for_rules(
  self : AuditReport,
  rules : Array[String],
) -> AuditReport {
  let entries : Array[AuditEntry] = []
  for entry in self.entries_list {
    if rules.contains(entry.rule_id) {
      entries.push(entry)
    }
  }
  AuditReport::new(
    run_id=self.run_id,
    decision_status=self.decision_status,
    entries~,
    missing=self.missing_fields,
    generated_by=self.generated_by,
  )
}

///|
pub fn AuditReport::for_subjects(
  self : AuditReport,
  subjects : Array[String],
) -> AuditReport {
  let entries : Array[AuditEntry] = []
  for entry in self.entries_list {
    if subjects.contains(entry.subject) {
      entries.push(entry)
    }
  }
  AuditReport::new(
    run_id=self.run_id,
    decision_status=self.decision_status,
    entries~,
    missing=self.missing_fields,
    generated_by=self.generated_by,
  )
}

///|
pub fn AuditTrail::append(self : AuditTrail, other : AuditTrail) -> AuditTrail {
  let result = AuditTrail::new(
    run_id=self.run_id + "+" + other.run_id,
    decision_status=if self.decision_status == "qualified" &&
      other.decision_status == "qualified" {
      "qualified"
    } else {
      "not_qualified"
    },
    missing_fields=self.missing_fields,
    source="append",
  )
  for entry in self.entries_list {
    result.record(entry)
  }
  for entry in other.entries_list {
    result.record(entry)
  }
  for field in other.missing_fields {
    if !result.missing_fields.contains(field) {
      result.missing_fields.push(field)
    }
  }
  result
}
