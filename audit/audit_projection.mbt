///|
pub(all) struct AuditSnapshot {
  run_id : String
  decision_status : String
  entry_count : Int
  passed_count : Int
  failed_count : Int
  missing_count : Int
  evidence_count : Int
  action_count : Int
  fingerprint : String
} derive(Debug, Eq)

///|
pub fn AuditSnapshot::is_qualified(self : AuditSnapshot) -> Bool {
  self.decision_status == "qualified" &&
  self.failed_count == 0 &&
  self.missing_count == 0
}

///|
pub fn AuditSnapshot::blocking_count(self : AuditSnapshot) -> Int {
  self.failed_count + self.missing_count
}

///|
pub fn AuditSnapshot::coverage(self : AuditSnapshot) -> Int {
  if self.entry_count == 0 {
    0
  } else {
    self.evidence_count * 100 / self.entry_count
  }
}

///|
pub fn AuditSnapshot::label(self : AuditSnapshot) -> String {
  self.run_id +
  ":" +
  self.decision_status +
  ";entries=" +
  self.entry_count.to_string() +
  ";blocking=" +
  self.blocking_count().to_string()
}

///|
pub(all) struct AuditDelta {
  before_run : String
  after_run : String
  entry_delta : Int
  passed_delta : Int
  failed_delta : Int
  missing_delta : Int
  evidence_delta : Int
  action_delta : Int
  fingerprint_changed : Bool
} derive(Debug, Eq)

///|
pub fn AuditDelta::is_improved(self : AuditDelta) -> Bool {
  self.failed_delta <= 0 &&
  self.missing_delta <= 0 &&
  self.evidence_delta >= 0 &&
  self.action_delta <= 0
}

///|
pub fn AuditDelta::blocking_delta(self : AuditDelta) -> Int {
  self.failed_delta + self.missing_delta
}

///|
pub fn AuditDelta::message(self : AuditDelta) -> String {
  let state = if self.is_improved() { "improved" } else { "needs-review" }
  self.before_run +
  "->" +
  self.after_run +
  ":" +
  state +
  ";blocking_delta=" +
  self.blocking_delta().to_string()
}

///|
pub fn AuditReport::snapshot(self : AuditReport) -> AuditSnapshot {
  {
    run_id: self.run_id,
    decision_status: self.decision_status,
    entry_count: self.entry_count(),
    passed_count: self.status_count("passed"),
    failed_count: self.status_count("failed"),
    missing_count: self.status_count("missing"),
    evidence_count: self.verified_evidence_count(),
    action_count: self.action_count(),
    fingerprint: self.fingerprint(),
  }
}

///|
pub fn AuditReport::delta_from(
  self : AuditReport,
  before : AuditReport,
) -> AuditDelta {
  let after_snapshot = self.snapshot()
  let before_snapshot = before.snapshot()
  {
    before_run: before_snapshot.run_id,
    after_run: after_snapshot.run_id,
    entry_delta: after_snapshot.entry_count - before_snapshot.entry_count,
    passed_delta: after_snapshot.passed_count - before_snapshot.passed_count,
    failed_delta: after_snapshot.failed_count - before_snapshot.failed_count,
    missing_delta: after_snapshot.missing_count - before_snapshot.missing_count,
    evidence_delta: after_snapshot.evidence_count -
    before_snapshot.evidence_count,
    action_delta: after_snapshot.action_count - before_snapshot.action_count,
    fingerprint_changed: after_snapshot.fingerprint !=
    before_snapshot.fingerprint,
  }
}

///|
pub fn AuditReport::checkpoint(self : AuditReport) -> String {
  let snapshot = self.snapshot()
  snapshot.label() + ";fingerprint=" + snapshot.fingerprint
}

///|
pub fn AuditReport::status_lines(self : AuditReport) -> Array[String] {
  let result : Array[String] = []
  let snapshot = self.snapshot()
  result.push("passed=" + snapshot.passed_count.to_string())
  result.push("failed=" + snapshot.failed_count.to_string())
  result.push("missing=" + snapshot.missing_count.to_string())
  result.push("evidence=" + snapshot.evidence_count.to_string())
  result.push("actions=" + snapshot.action_count.to_string())
  result
}

///|
pub fn AuditReport::is_replay_equivalent(
  self : AuditReport,
  other : AuditReport,
) -> Bool {
  self.fingerprint() == other.fingerprint() &&
  self.decision_status == other.decision_status &&
  self.entries_list == other.entries_list &&
  self.missing_fields == other.missing_fields
}

///|
pub fn AuditReport::review_lines(self : AuditReport) -> Array[String] {
  let result : Array[String] = []
  for item in self.review_priority() {
    result.push("review:" + item)
  }
  if result.length() == 0 {
    result.push("review:none")
  }
  result
}

///|
pub fn AuditReport::subject_lines(self : AuditReport) -> Array[String] {
  let result : Array[String] = []
  for subject in self.subjects() {
    result.push(subject + "=" + self.subject_status(subject))
  }
  result
}

///|
pub fn AuditReport::projection(self : AuditReport) -> Array[String] {
  let result = self.status_lines()
  for line in self.review_lines() {
    result.push(line)
  }
  for line in self.subject_lines() {
    result.push(line)
  }
  result
}
