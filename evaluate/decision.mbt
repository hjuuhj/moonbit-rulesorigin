///|
pub(all) enum RuleStatus {
  Passed
  Failed
  Missing
} derive(Debug, Eq)

///|
pub(all) struct EvidenceRef {
  id : String
  subject : String
  status : @core.EvidenceStatus
  note : String
}

///|
pub fn EvidenceRef::new(
  id~ : String,
  subject~ : String,
  status~ : @core.EvidenceStatus,
  note~ : String,
) -> EvidenceRef {
  { id, subject, status, note }
}

///|
pub(all) struct RuleEvaluation {
  rule_id : String
  status : RuleStatus
  reason : String
  evidence : Array[EvidenceRef]
}

///|
pub fn RuleEvaluation::new(
  rule_id~ : String,
  status~ : RuleStatus,
  reason~ : String,
  evidence~ : Array[EvidenceRef],
) -> RuleEvaluation {
  { rule_id, status, reason, evidence }
}

///|
pub fn RuleEvaluation::rule_id(self : RuleEvaluation) -> String {
  self.rule_id
}

///|
pub fn RuleEvaluation::status(self : RuleEvaluation) -> RuleStatus {
  self.status
}

///|
pub fn RuleEvaluation::reason(self : RuleEvaluation) -> String {
  self.reason
}

///|
pub fn RuleEvaluation::evidence(self : RuleEvaluation) -> Array[EvidenceRef] {
  self.evidence.copy()
}

///|
pub(all) struct Decision {
  final_status : @core.DecisionStatus
  evaluations : Array[RuleEvaluation]
  missing : Array[String]
}

///|
pub fn Decision::new(
  final_status~ : @core.DecisionStatus,
  evaluations~ : Array[RuleEvaluation],
  missing~ : Array[String],
) -> Decision {
  { final_status, evaluations, missing }
}

///|
pub fn Decision::status(self : Decision) -> @core.DecisionStatus {
  self.final_status
}

///|
pub fn Decision::rule_evaluations(self : Decision) -> Array[RuleEvaluation] {
  self.evaluations.copy()
}

///|
pub fn Decision::missing_fields(self : Decision) -> Array[String] {
  self.missing.copy()
}
