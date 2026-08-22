///|
pub(all) enum ReviewDecision {
  Accept
  AcceptWithWarning
  RequestEvidence
  RejectConflict
} derive(Debug, Eq)

///|
pub fn ReviewDecision::label(self : ReviewDecision) -> String {
  match self {
    ReviewDecision::Accept => "accept"
    ReviewDecision::AcceptWithWarning => "accept_with_warning"
    ReviewDecision::RequestEvidence => "request_evidence"
    ReviewDecision::RejectConflict => "reject_conflict"
  }
}

///|
pub(all) struct ReviewPolicy {
  minimum_confidence : Int
  require_evidence : Bool
  reject_conflict : Bool
  allowed_regions : Array[String]
} derive(Debug, Eq)

///|
pub fn ReviewPolicy::new(
  minimum_confidence~ : Int,
  require_evidence~ : Bool,
  reject_conflict~ : Bool,
  allowed_regions~ : Array[String],
) -> ReviewPolicy {
  {
    minimum_confidence,
    require_evidence,
    reject_conflict,
    allowed_regions: allowed_regions.copy(),
  }
}

///|
pub fn ReviewPolicy::allows_region(
  self : ReviewPolicy,
  region : String,
) -> Bool {
  self.allowed_regions.length() == 0 || self.allowed_regions.contains(region)
}

///|
pub fn DeclarationLedger::review_decision(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
  policy~ : ReviewPolicy,
) -> ReviewDecision {
  if policy.reject_conflict &&
    self.conflicts_for(material_id~, date~).length() > 0 {
    return ReviewDecision::RejectConflict
  }
  let active = self.active_for(material_id~, date~)
  if active.length() == 0 {
    return ReviewDecision::RequestEvidence
  }
  for record in active {
    if policy.require_evidence && !record.has_evidence() {
      return ReviewDecision::RequestEvidence
    }
    if record.confidence < policy.minimum_confidence {
      return ReviewDecision::AcceptWithWarning
    }
    if !policy.allows_region(record.region) {
      return ReviewDecision::AcceptWithWarning
    }
  }
  ReviewDecision::Accept
}

///|
pub fn DeclarationLedger::review_queue_by_policy(
  self : DeclarationLedger,
  date~ : String,
  policy~ : ReviewPolicy,
) -> Array[String] {
  let result : Array[String] = []
  for material in self.materials() {
    let decision = self.review_decision(material_id=material, date~, policy~)
    if decision != ReviewDecision::Accept {
      result.push(material + ":" + decision.label())
    }
  }
  result
}

///|
pub fn DeclarationLedger::policy_ready(
  self : DeclarationLedger,
  date~ : String,
  policy~ : ReviewPolicy,
) -> Bool {
  self.review_queue_by_policy(date~, policy~).length() == 0
}

///|
pub fn DeclarationLedger::policy_score(
  self : DeclarationLedger,
  date~ : String,
  policy~ : ReviewPolicy,
) -> Int {
  let total = self.materials().length()
  if total == 0 {
    return 0
  }
  (total - self.review_queue_by_policy(date~, policy~).length()) * 100 / total
}
