///|
pub fn DeclarationLedger::export_rows(
  self : DeclarationLedger,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for record in self.records {
    if record.is_active(date) {
      let evidence = if record.evidence_ids.length() == 0 {
        ""
      } else {
        record.evidence_ids[0]
      }
      result.push(
        record.id +
        "," +
        record.supplier +
        "," +
        record.material_id +
        "," +
        origin_label(record.origin) +
        "," +
        record.region +
        "," +
        evidence +
        "," +
        record.confidence.to_string(),
      )
    }
  }
  result
}

///|
fn origin_label(origin : @core.OriginStatus) -> String {
  match origin {
    @core.OriginStatus::Originating => "originating"
    @core.OriginStatus::NonOriginating => "non_originating"
    @core.OriginStatus::Unknown => "unknown"
  }
}

///|
pub fn DeclarationLedger::export_header() -> String {
  "id,supplier,material_id,origin,region,evidence_id,confidence"
}

///|
pub fn DeclarationLedger::export_csv(
  self : DeclarationLedger,
  date~ : String,
) -> String {
  let builder = StringBuilder(size_hint=256)
  builder.write_string(DeclarationLedger::export_header())
  builder.write_char('\n')
  for row in self.export_rows(date~) {
    builder.write_string(row)
    builder.write_char('\n')
  }
  builder.to_string()
}

///|
pub fn DeclarationLedger::export_material(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for record in self.active_for(material_id~, date~) {
    result.push(
      record.id +
      ":" +
      origin_label(record.origin) +
      ":" +
      record.confidence.to_string(),
    )
  }
  result
}

///|
pub fn DeclarationLedger::export_supplier(
  self : DeclarationLedger,
  supplier~ : String,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for record in self.active_for_supplier(supplier~, date~) {
    result.push(
      record.material_id +
      ":" +
      record.region +
      ":" +
      record.confidence.to_string(),
    )
  }
  result
}

///|
pub fn DeclarationLedger::export_review_queue(
  self : DeclarationLedger,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for material in self.needs_review(date~) {
    let issue_count = self.issues_for(material_id=material, date~).length()
    result.push(material + ":" + issue_count.to_string())
  }
  result
}

///|
pub fn DeclarationLedger::export_quality_line(
  self : DeclarationLedger,
  date~ : String,
) -> String {
  let summary = self.summary(date~)
  "total=" +
  summary.total.to_string() +
  " active=" +
  summary.active.to_string() +
  " evidence=" +
  summary.with_evidence.to_string() +
  " conflicts=" +
  summary.conflicts.to_string() +
  " score=" +
  summary.quality_score().to_string()
}
