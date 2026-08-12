///|
pub(all) enum EvidenceKind {
  SupplierDeclaration
  CommercialInvoice
  ProductionRecord
  ClassificationRuling
  UserNote
} derive(Debug, Eq)

///|
pub(all) struct Evidence {
  id : String
  kind : EvidenceKind
  source_reference : String
  provider : String
  status : EvidenceStatus
  note : String
}

///|
pub fn Evidence::new(
  id~ : String,
  kind~ : EvidenceKind,
  source_reference~ : String,
  provider~ : String,
  status~ : EvidenceStatus,
  note? : String = "",
) -> Evidence raise InputError {
  let checked_id = validate_identifier(id, "evidence.id")
  { id: checked_id, kind, source_reference, provider, status, note }
}
