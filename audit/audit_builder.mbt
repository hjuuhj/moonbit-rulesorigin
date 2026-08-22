///|
fn rule_status_label(status : @evaluate.RuleStatus) -> String {
  match status {
    @evaluate.RuleStatus::Passed => "passed"
    @evaluate.RuleStatus::Failed => "failed"
    @evaluate.RuleStatus::Missing => "missing"
  }
}

///|
fn decision_status_label(status : @core.DecisionStatus) -> String {
  match status {
    @core.DecisionStatus::Qualified => "qualified"
    @core.DecisionStatus::NotQualified => "not_qualified"
    @core.DecisionStatus::InsufficientInformation => "insufficient_information"
  }
}

///|
pub fn AuditTrail::from_decision(
  run_id~ : String,
  decision~ : @evaluate.Decision,
) -> AuditTrail {
  let trail = AuditTrail::new(
    run_id~,
    decision_status=decision_status_label(decision.status()),
    missing_fields=decision.missing_fields(),
    source="evaluate.Decision",
  )
  let mut sequence = 0
  for evaluation in decision.rule_evaluations() {
    let evidence_ids : Array[String] = []
    let subjects : Array[String] = []
    for evidence in evaluation.evidence() {
      evidence_ids.push(evidence.id)
      subjects.push(evidence.subject)
    }
    let subject = if subjects.length() == 0 { "decision" } else { subjects[0] }
    let action = match evaluation.status() {
      @evaluate.RuleStatus::Passed => "none"
      @evaluate.RuleStatus::Failed => "review rule inputs"
      @evaluate.RuleStatus::Missing => "collect missing evidence"
    }
    trail.record(
      AuditEntry::new(
        sequence~,
        run_id~,
        rule_id=evaluation.rule_id(),
        subject~,
        status=rule_status_label(evaluation.status()),
        message=evaluation.reason(),
        evidence_ids~,
        action~,
      ),
    )
    sequence = sequence + 1
  }
  trail
}

///|
pub fn AuditReport::from_trail(trail : AuditTrail) -> AuditReport {
  AuditReport::new(
    run_id=trail.run_id(),
    decision_status=trail.decision_status(),
    entries=trail.entries(),
    missing=trail.missing(),
    generated_by=trail.source(),
  )
}

///|
pub fn AuditReport::new(
  run_id~ : String,
  decision_status~ : String,
  entries~ : Array[AuditEntry],
  missing~ : Array[String],
  generated_by? : String = "audit",
) -> AuditReport {
  let report = {
    run_id,
    decision_status,
    entries_list: entries.copy(),
    missing_fields: missing.copy(),
    generated_by,
  }
  report.sort_entries()
  report
}

///|
fn AuditReport::sort_entries(self : AuditReport) -> Unit {
  for i in 0..<self.entries_list.length() {
    for j in (i + 1)..<self.entries_list.length() {
      if self.entries_list[j].sequence < self.entries_list[i].sequence {
        let value = self.entries_list[i]
        self.entries_list[i] = self.entries_list[j]
        self.entries_list[j] = value
      }
    }
  }
}
