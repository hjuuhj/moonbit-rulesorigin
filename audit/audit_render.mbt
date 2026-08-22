///|
pub fn AuditReport::render_text(self : AuditReport) -> String {
  let builder = StringBuilder(size_hint=256)
  builder.write_string("run: ")
  builder.write_string(self.run_id)
  builder.write_string("\nstatus: ")
  builder.write_string(self.decision_status)
  builder.write_string("\n")
  for entry in self.entries_list {
    builder.write_string(entry.display_line())
    builder.write_string("\n")
  }
  if self.missing_fields.length() > 0 {
    builder.write_string("missing:\n")
    for field in self.missing_fields {
      builder.write_string("- ")
      builder.write_string(field)
      builder.write_string("\n")
    }
  }
  builder.to_string()
}

///|
pub fn AuditReport::render_compact(self : AuditReport) -> String {
  self.decision_status +
  ":" +
  self.entries_list.length().to_string() +
  ":" +
  self.missing_fields.length().to_string()
}

///|
pub fn AuditReport::render_actions(self : AuditReport) -> String {
  let builder = StringBuilder(size_hint=128)
  for action in self.missing_actions() {
    builder.write_string(action)
    builder.write_string("\n")
  }
  builder.to_string()
}

///|
pub fn AuditReport::render_subject(
  self : AuditReport,
  subject : String,
) -> String {
  let builder = StringBuilder(size_hint=128)
  for entry in self.by_subject(subject) {
    builder.write_string(entry.display_line())
    builder.write_string("\n")
  }
  builder.to_string()
}

///|
pub fn AuditReport::summary_line(self : AuditReport) -> String {
  "status=" +
  self.decision_status +
  " rules=" +
  self.entries_list.length().to_string() +
  " evidence=" +
  self.evidence_ids().length().to_string() +
  " actions=" +
  self.missing_actions().length().to_string()
}
