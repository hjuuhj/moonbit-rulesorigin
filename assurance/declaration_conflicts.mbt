///|
pub fn DeclarationLedger::conflicts_for(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
) -> Array[DeclarationConflict] {
  let active = self.active_for(material_id~, date~)
  let result : Array[DeclarationConflict] = []
  for i in 0..<active.length() {
    for j in (i + 1)..<active.length() {
      let left = active[i]
      let right = active[j]
      if !same_origin(left, right) {
        result.push(DeclarationConflict::new(material_id~, left~, right~))
      }
    }
  }
  result
}

///|
pub fn DeclarationLedger::issues_for(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
) -> Array[DeclarationIssue] {
  let result : Array[DeclarationIssue] = []
  for record in self.active_for(material_id~, date~) {
    if !record.has_evidence() {
      result.push(
        DeclarationIssue::new(
          kind=DeclarationIssueKind::MissingEvidence,
          severity=IssueSeverity::Error,
          declaration_id=record.id,
          material_id=record.material_id,
          message="declaration has no evidence reference",
        ),
      )
    }
    if !record.is_high_confidence() {
      result.push(
        DeclarationIssue::new(
          kind=DeclarationIssueKind::LowConfidence,
          severity=IssueSeverity::Warning,
          declaration_id=record.id,
          material_id=record.material_id,
          message="declaration confidence is below 70",
        ),
      )
    }
  }
  for conflict in self.conflicts_for(material_id~, date~) {
    result.push(
      DeclarationIssue::new(
        kind=DeclarationIssueKind::Conflict,
        severity=IssueSeverity::Error,
        declaration_id=conflict.left_id,
        material_id=conflict.material_id,
        message=conflict.message,
      ),
    )
  }
  result
}

///|
pub fn DeclarationLedger::all_issues(
  self : DeclarationLedger,
  date~ : String,
) -> Array[DeclarationIssue] {
  let result : Array[DeclarationIssue] = []
  for material in self.materials() {
    for issue in self.issues_for(material_id=material, date~) {
      result.push(issue)
    }
  }
  result
}

///|
pub fn DeclarationLedger::conflicted_materials(
  self : DeclarationLedger,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for material in self.materials() {
    if self.conflicts_for(material_id=material, date~).length() > 0 {
      result.push(material)
    }
  }
  result
}
