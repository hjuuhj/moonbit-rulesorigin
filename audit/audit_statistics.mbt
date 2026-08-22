///|
pub fn AuditReport::status_histogram(
  self : AuditReport,
) -> Array[(String, Int)] {
  [
    ("passed", self.status_count("passed")),
    ("failed", self.status_count("failed")),
    ("missing", self.status_count("missing")),
  ]
}

///|
pub fn AuditReport::blocking_rate(self : AuditReport) -> Int {
  if self.entries_list.length() == 0 {
    0
  } else {
    self.blocking_entries().length() * 100 / self.entries_list.length()
  }
}

///|
pub fn AuditReport::subject_evidence_counts(
  self : AuditReport,
) -> Array[(String, Int)] {
  let result : Array[(String, Int)] = []
  for subject in self.subjects() {
    let mut count = 0
    for entry in self.by_subject(subject) {
      count = count + entry.evidence_ids.length()
    }
    result.push((subject, count))
  }
  result
}

///|
pub fn AuditReport::action_lines(self : AuditReport) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries_list {
    if entry.action != "" && entry.action != "none" {
      result.push(entry.rule_id + ":" + entry.action)
    }
  }
  for field in self.missing_fields {
    result.push("field:" + field)
  }
  result
}

///|
pub fn AuditReport::duplicate_sequences(self : AuditReport) -> Array[Int] {
  let result : Array[Int] = []
  for i in 0..<self.entries_list.length() {
    for j in (i + 1)..<self.entries_list.length() {
      if self.entries_list[i].sequence == self.entries_list[j].sequence &&
        !result.contains(self.entries_list[i].sequence) {
        result.push(self.entries_list[i].sequence)
      }
    }
  }
  result
}

///|
pub fn AuditReport::sequence_is_contiguous(self : AuditReport) -> Bool {
  for index, entry in self.entries_list {
    if entry.sequence != index {
      return false
    }
  }
  true
}

///|
pub fn AuditReport::subject_status(
  self : AuditReport,
  subject : String,
) -> String {
  let entries = self.by_subject(subject)
  if entries.length() == 0 {
    return "unknown"
  }
  for entry in entries {
    if entry.status == "failed" {
      return "failed"
    }
    if entry.status == "missing" {
      return "missing"
    }
  }
  "passed"
}

///|
pub fn AuditReport::has_rule(self : AuditReport, rule_id : String) -> Bool {
  self.rule_ids().contains(rule_id)
}

///|
pub fn AuditReport::all_rules_passed(self : AuditReport) -> Bool {
  self.status_count("failed") == 0 && self.status_count("missing") == 0
}

///|
pub fn AuditReport::review_priority(self : AuditReport) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries_list {
    if entry.status == "failed" {
      result.push("high:" + entry.rule_id)
    } else if entry.status == "missing" {
      result.push("medium:" + entry.rule_id)
    }
  }
  for field in self.missing_fields {
    result.push("medium:field:" + field)
  }
  result
}
