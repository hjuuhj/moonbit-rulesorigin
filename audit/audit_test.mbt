///|
test "audit report preserves evidence and creates missing actions" {
  let evidence = @evaluate.EvidenceRef::new(
    id="ev-1",
    subject="chip",
    status=@core.EvidenceStatus::Verified,
    note="supplier declaration verified",
  )
  let evaluation = @evaluate.RuleEvaluation::new(
    rule_id="phone-rvc",
    status=@evaluate.RuleStatus::Missing,
    reason="RVC denominator is missing",
    evidence=[evidence],
  )
  let decision = @evaluate.Decision::new(
    final_status=@core.DecisionStatus::InsufficientInformation,
    evaluations=[evaluation],
    missing=["materials.total_value"],
  )
  let trail = @audit.AuditTrail::from_decision(run_id="run-1", decision~)
  let report = @audit.AuditReport::from_trail(trail)
  inspect(report.entries().length(), content="1")
  inspect(report.missing_actions().length(), content="2")
  inspect(report.status_label(), content="insufficient_information")
  inspect(report.by_subject("chip").length(), content="1")
  inspect(report.render_text().contains("phone-rvc"), content="true")
}

///|
test "audit report sorts entries and counts statuses" {
  let first = @audit.AuditEntry::new(
    sequence=2,
    run_id="run-2",
    rule_id="r2",
    subject="b",
    status="failed",
    message="classification failed",
    evidence_ids=[],
  )
  let second = @audit.AuditEntry::new(
    sequence=1,
    run_id="run-2",
    rule_id="r1",
    subject="a",
    status="passed",
    message="classification passed",
    evidence_ids=[],
  )
  let report = @audit.AuditReport::new(
    run_id="run-2",
    decision_status="not_qualified",
    entries=[first, second],
    missing=[],
  )
  inspect(report.entries()[0].sequence, content="1")
  inspect(report.status_count("passed"), content="1")
  inspect(report.status_count("failed"), content="1")
  inspect(report.is_blocking(), content="true")
}

///|
test "audit report exposes deterministic fingerprint and evidence coverage" {
  let entry = @audit.AuditEntry::new(
    sequence=1,
    run_id="run-3",
    rule_id="rvc",
    subject="board",
    status="passed",
    message="threshold met",
    evidence_ids=["ev-board"],
  )
  let report = @audit.AuditReport::new(
    run_id="run-3",
    decision_status="qualified",
    entries=[entry],
    missing=[],
  )
  inspect(report.evidence_coverage(), content="100")
  inspect(report.fingerprint().contains("run-3"), content="true")
  inspect(report.render_markdown().contains("Audit report"), content="true")
  inspect(report.action_count(), content="0")
}

///|
test "audit trail assigns contiguous sequences to multiple evaluations" {
  let first = @evaluate.RuleEvaluation::new(
    rule_id="r1",
    status=@evaluate.RuleStatus::Passed,
    reason="passed",
    evidence=[],
  )
  let second = @evaluate.RuleEvaluation::new(
    rule_id="r2",
    status=@evaluate.RuleStatus::Failed,
    reason="failed",
    evidence=[],
  )
  let decision = @evaluate.Decision::new(
    final_status=@core.DecisionStatus::NotQualified,
    evaluations=[first, second],
    missing=[],
  )
  let report = @audit.AuditReport::from_trail(
    @audit.AuditTrail::from_decision(run_id="multi", decision~),
  )
  inspect(report.entries()[0].sequence, content="0")
  inspect(report.entries()[1].sequence, content="1")
  inspect(report.sequence_is_contiguous(), content="true")
}

///|
test "audit JSONL escapes structured text" {
  let entry = @audit.AuditEntry::new(
    sequence=0,
    run_id="run\"1",
    rule_id="r\\1",
    subject="line\nsubject",
    status="passed",
    message="ok",
    evidence_ids=[],
  )
  let report = @audit.AuditReport::new(
    run_id="run\"1",
    decision_status="qualified",
    entries=[entry],
    missing=[],
  )
  let line = report.render_json_lines()[0]
  inspect(line.contains("run\\\"1"), content="true")
  inspect(line.contains("line\\nsubject"), content="true")
}
