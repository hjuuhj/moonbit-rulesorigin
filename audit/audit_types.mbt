///|
pub(all) struct AuditEntry {
  sequence : Int
  run_id : String
  rule_id : String
  subject : String
  status : String
  message : String
  evidence_ids : Array[String]
  action : String
  tags : Array[String]
} derive(Debug, Eq)

///|
pub fn AuditEntry::new(
  sequence~ : Int,
  run_id~ : String,
  rule_id~ : String,
  subject~ : String,
  status~ : String,
  message~ : String,
  evidence_ids~ : Array[String],
  action? : String = "",
  tags? : Array[String] = [],
) -> AuditEntry {
  {
    sequence,
    run_id,
    rule_id,
    subject,
    status,
    message,
    evidence_ids: evidence_ids.copy(),
    action,
    tags: tags.copy(),
  }
}

///|
pub fn AuditEntry::is_blocking(self : AuditEntry) -> Bool {
  self.status == "failed" || self.status == "missing"
}

///|
pub fn AuditEntry::has_evidence(self : AuditEntry) -> Bool {
  self.evidence_ids.length() > 0
}

///|
pub fn AuditEntry::with_tag(self : AuditEntry, tag : String) -> AuditEntry {
  self.tags.push(tag)
  self
}

///|
pub fn AuditEntry::display_line(self : AuditEntry) -> String {
  "[" +
  self.status +
  "] " +
  self.rule_id +
  " / " +
  self.subject +
  ": " +
  self.message
}

///|
pub(all) struct AuditTrail {
  run_id : String
  decision_status : String
  mut entries_list : Array[AuditEntry]
  missing_fields : Array[String]
  source : String
} derive(Debug, Eq)

///|
pub fn AuditTrail::new(
  run_id~ : String,
  decision_status~ : String,
  missing_fields~ : Array[String],
  source? : String = "manual",
) -> AuditTrail {
  {
    run_id,
    decision_status,
    entries_list: [],
    missing_fields: missing_fields.copy(),
    source,
  }
}

///|
pub fn AuditTrail::record(self : AuditTrail, entry : AuditEntry) -> Unit {
  self.entries_list.push(entry)
}

///|
pub fn AuditTrail::entries(self : AuditTrail) -> Array[AuditEntry] {
  self.entries_list.copy()
}

///|
pub fn AuditTrail::missing(self : AuditTrail) -> Array[String] {
  self.missing_fields.copy()
}

///|
pub fn AuditTrail::run_id(self : AuditTrail) -> String {
  self.run_id
}

///|
pub fn AuditTrail::decision_status(self : AuditTrail) -> String {
  self.decision_status
}

///|
pub fn AuditTrail::source(self : AuditTrail) -> String {
  self.source
}

///|
pub(all) struct AuditReport {
  run_id : String
  decision_status : String
  entries_list : Array[AuditEntry]
  missing_fields : Array[String]
  generated_by : String
} derive(Debug, Eq)
