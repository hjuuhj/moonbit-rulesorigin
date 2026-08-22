///|
pub fn AuditReport::fingerprint(self : AuditReport) -> String {
  let builder = StringBuilder(size_hint=256)
  builder.write_string(self.run_id)
  builder.write_char('|')
  builder.write_string(self.decision_status)
  for entry in self.entries_list {
    builder.write_char('|')
    builder.write_string(entry.rule_id)
    builder.write_char(':')
    builder.write_string(entry.subject)
    builder.write_char(':')
    builder.write_string(entry.status)
    for evidence_id in entry.evidence_ids {
      builder.write_char(':')
      builder.write_string(evidence_id)
    }
  }
  builder.to_string()
}

///|
pub fn AuditReport::evidence_coverage(self : AuditReport) -> Int {
  if self.entries_list.length() == 0 {
    return 0
  }
  self.verified_entries().length() * 100 / self.entries_list.length()
}

///|
pub fn AuditReport::action_count(self : AuditReport) -> Int {
  self.missing_actions().length()
}

///|
pub fn AuditReport::verified_evidence_count(self : AuditReport) -> Int {
  self.evidence_ids().length()
}

///|
pub fn AuditReport::entry_count(self : AuditReport) -> Int {
  self.entries_list.length()
}

///|
pub fn AuditReport::sequence_sum(self : AuditReport) -> Int {
  let mut result = 0
  for entry in self.entries_list {
    result = result + entry.sequence
  }
  result
}
