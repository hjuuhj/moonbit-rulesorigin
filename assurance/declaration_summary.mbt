///|
pub fn DeclarationLedger::summary(
  self : DeclarationLedger,
  date~ : String,
) -> DeclarationSummary {
  let summary = DeclarationSummary::empty()
  summary.total = self.records.length()
  for record in self.records {
    if record.is_active(date) {
      summary.active = summary.active + 1
    } else if record.valid_from < date {
      summary.expired = summary.expired + 1
    }
    if record.has_evidence() {
      summary.with_evidence = summary.with_evidence + 1
    } else {
      summary.without_evidence = summary.without_evidence + 1
    }
    if !record.is_high_confidence() {
      summary.low_confidence = summary.low_confidence + 1
    }
  }
  summary.conflicts = self.conflicted_materials(date~).length()
  summary
}

///|
pub fn DeclarationSummary::is_ready(self : DeclarationSummary) -> Bool {
  self.active > 0 && self.without_evidence == 0 && self.conflicts == 0
}

///|
pub fn DeclarationSummary::quality_score(self : DeclarationSummary) -> Int {
  if self.total == 0 {
    return 0
  }
  let evidence_score = self.with_evidence * 100 / self.total
  let conflict_penalty = self.conflicts * 20
  let confidence_penalty = self.low_confidence * 5
  let score = evidence_score - conflict_penalty - confidence_penalty
  if score < 0 {
    0
  } else if score > 100 {
    100
  } else {
    score
  }
}

///|
pub fn DeclarationSummary::message(self : DeclarationSummary) -> String {
  if self.total == 0 {
    return "no supplier declarations"
  }
  if self.conflicts > 0 {
    return "supplier declarations contain conflicts"
  }
  if self.without_evidence > 0 {
    return "supplier declarations need evidence references"
  }
  if self.low_confidence > 0 {
    return "supplier declarations need confidence review"
  }
  "supplier declarations are ready for evaluation"
}

///|
pub fn DeclarationLedger::ready_materials(
  self : DeclarationLedger,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for material in self.materials() {
    if self.issues_for(material_id=material, date~).length() == 0 {
      result.push(material)
    }
  }
  result
}

///|
pub fn DeclarationLedger::needs_review(
  self : DeclarationLedger,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for material in self.materials() {
    if self.issues_for(material_id=material, date~).length() > 0 {
      result.push(material)
    }
  }
  result
}
