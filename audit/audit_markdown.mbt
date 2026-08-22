///|
pub fn AuditReport::render_markdown(self : AuditReport) -> String {
  let builder = StringBuilder(size_hint=512)
  builder.write_string("# Audit report\n\n")
  builder.write_string("- Run: `")
  builder.write_string(self.run_id)
  builder.write_string("`\n- Status: `")
  builder.write_string(self.decision_status)
  builder.write_string("`\n- Evidence coverage: ")
  builder.write_string(self.evidence_coverage().to_string())
  builder.write_string("%\n\n")
  builder.write_string("| Rule | Subject | Status | Evidence |\n")
  builder.write_string("| --- | --- | --- | --- |\n")
  for entry in self.entries_list {
    builder.write_string("| ")
    builder.write_string(entry.rule_id)
    builder.write_string(" | ")
    builder.write_string(entry.subject)
    builder.write_string(" | ")
    builder.write_string(entry.status)
    builder.write_string(" | ")
    builder.write_string(entry.evidence_ids.length().to_string())
    builder.write_string(" |\n")
  }
  if self.missing_fields.length() > 0 {
    builder.write_string("\n## Missing actions\n\n")
    for action in self.missing_actions() {
      builder.write_string("- ")
      builder.write_string(action)
      builder.write_string("\n")
    }
  }
  builder.to_string()
}

///|
fn json_escape(value : String) -> String {
  let builder = StringBuilder(size_hint=value.length() + 8)
  for c in value {
    match c {
      '"' => builder.write_string("\\\"")
      '\\' => builder.write_string("\\\\")
      '\n' => builder.write_string("\\n")
      '\r' => builder.write_string("\\r")
      '\t' => builder.write_string("\\t")
      _ => builder.write_char(c)
    }
  }
  builder.to_string()
}

///|
pub fn AuditReport::render_json_lines(self : AuditReport) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries_list {
    result.push(
      "{\"run_id\":\"" +
      json_escape(entry.run_id) +
      "\",\"rule_id\":\"" +
      json_escape(entry.rule_id) +
      "\",\"subject\":\"" +
      json_escape(entry.subject) +
      "\",\"status\":\"" +
      entry.status +
      "\"}",
    )
  }
  result
}

///|
pub fn AuditReport::render_actions_markdown(self : AuditReport) -> String {
  let builder = StringBuilder(size_hint=128)
  for action in self.missing_actions() {
    builder.write_string("- ")
    builder.write_string(action)
    builder.write_char('\n')
  }
  builder.to_string()
}
