///|
pub(all) suberror DeclarationError {
  DuplicateId(String)
  InvalidPeriod(String, String)
  InvalidConfidence(Int)
  EmptySupplier(String)
  EmptyMaterial(String)
  InvalidDate(String)
  EmptyIdentifier(String)
} derive(Debug, Eq)

///|
pub(all) enum DeclarationIssueKind {
  MissingEvidence
  Expired
  Conflict
  LowConfidence
  SupplierMismatch
  MaterialMismatch
} derive(Debug, Eq)

///|
pub(all) enum IssueSeverity {
  Info
  Warning
  Error
} derive(Debug, Eq)

///|
pub(all) struct DeclarationRecord {
  id : String
  supplier : String
  material_id : String
  origin : @core.OriginStatus
  region : String
  valid_from : String
  valid_until : String?
  evidence_ids : Array[String]
  confidence : Int
  note : String
} derive(Debug, Eq)

///|
pub fn DeclarationRecord::new(
  id~ : String,
  supplier~ : String,
  material_id~ : String,
  origin~ : @core.OriginStatus,
  region~ : String,
  valid_from~ : String,
  valid_until? : String? = None,
  evidence_ids? : Array[String] = [],
  confidence~ : Int,
  note? : String = "",
) -> DeclarationRecord raise DeclarationError {
  if id == "" {
    raise DeclarationError::EmptyIdentifier("declaration.id")
  }
  let checked_id = id
  let checked_supplier = if supplier == "" {
    raise DeclarationError::EmptySupplier(id)
  } else {
    supplier
  }
  let checked_material = if material_id == "" {
    raise DeclarationError::EmptyMaterial(id)
  } else {
    material_id
  }
  let from = @core.validate_date(valid_from) catch {
    @core.InputError::InvalidDate(value) =>
      raise DeclarationError::InvalidDate(value)
    _ => raise DeclarationError::InvalidDate(valid_from)
  }
  let until = match valid_until {
    Some(value) =>
      Some(
        @core.validate_date(value) catch {
          @core.InputError::InvalidDate(bad) =>
            raise DeclarationError::InvalidDate(bad)
          _ => raise DeclarationError::InvalidDate(value)
        },
      )
    None => None
  }
  match until {
    Some(value) if value < from =>
      raise DeclarationError::InvalidPeriod(from, value)
    _ => ()
  }
  if confidence < 0 || confidence > 100 {
    raise DeclarationError::InvalidConfidence(confidence)
  }
  {
    id: checked_id,
    supplier: checked_supplier,
    material_id: checked_material,
    origin,
    region,
    valid_from: from,
    valid_until: until,
    evidence_ids: evidence_ids.copy(),
    confidence,
    note,
  }
}

///|
pub fn DeclarationRecord::is_active(
  self : DeclarationRecord,
  date : String,
) -> Bool {
  if date < self.valid_from {
    return false
  }
  match self.valid_until {
    Some(value) => date <= value
    None => true
  }
}

///|
pub fn DeclarationRecord::has_evidence(self : DeclarationRecord) -> Bool {
  self.evidence_ids.length() > 0
}

///|
pub fn DeclarationRecord::is_high_confidence(self : DeclarationRecord) -> Bool {
  self.confidence >= 70
}

///|
pub(all) struct DeclarationIssue {
  kind : DeclarationIssueKind
  severity : IssueSeverity
  declaration_id : String
  material_id : String
  message : String
} derive(Debug, Eq)

///|
pub fn DeclarationIssue::new(
  kind~ : DeclarationIssueKind,
  severity~ : IssueSeverity,
  declaration_id~ : String,
  material_id~ : String,
  message~ : String,
) -> DeclarationIssue {
  { kind, severity, declaration_id, material_id, message }
}

///|
pub(all) struct DeclarationConflict {
  material_id : String
  left_id : String
  right_id : String
  left_origin : @core.OriginStatus
  right_origin : @core.OriginStatus
  message : String
} derive(Debug, Eq)

///|
pub fn DeclarationConflict::new(
  material_id~ : String,
  left~ : DeclarationRecord,
  right~ : DeclarationRecord,
) -> DeclarationConflict {
  {
    material_id,
    left_id: left.id,
    right_id: right.id,
    left_origin: left.origin,
    right_origin: right.origin,
    message: "active declarations disagree for " + material_id,
  }
}

///|
pub(all) struct DeclarationSummary {
  mut total : Int
  mut active : Int
  mut expired : Int
  mut with_evidence : Int
  mut without_evidence : Int
  mut conflicts : Int
  mut low_confidence : Int
} derive(Debug, Eq)

///|
pub fn DeclarationSummary::empty() -> DeclarationSummary {
  {
    total: 0,
    active: 0,
    expired: 0,
    with_evidence: 0,
    without_evidence: 0,
    conflicts: 0,
    low_confidence: 0,
  }
}
