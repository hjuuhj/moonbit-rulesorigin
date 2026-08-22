///|
pub(all) struct SupplierSnapshot {
  supplier : String
  active_materials : Int
  originating_materials : Int
  unknown_materials : Int
  evidence_rate : Int
  confidence : Int
  review_required : Bool
} derive(Debug, Eq)

///|
pub fn DeclarationLedger::supplier_snapshot(
  self : DeclarationLedger,
  supplier~ : String,
  date~ : String,
) -> SupplierSnapshot {
  let active : Array[String] = []
  let mut originating = 0
  let mut unknown = 0
  let mut total_confidence = 0
  let mut evidence = 0
  for record in self.active_for_supplier(supplier~, date~) {
    if !active.contains(record.material_id) {
      active.push(record.material_id)
    }
    total_confidence = total_confidence + record.confidence
    if record.has_evidence() {
      evidence = evidence + 1
    }
    match record.origin {
      @core.OriginStatus::Originating => originating = originating + 1
      @core.OriginStatus::Unknown => unknown = unknown + 1
      _ => ()
    }
  }
  let declarations = self.active_for_supplier(supplier~, date~).length()
  let confidence = if declarations == 0 {
    0
  } else {
    total_confidence / declarations
  }
  let evidence_rate = if declarations == 0 {
    0
  } else {
    evidence * 100 / declarations
  }
  {
    supplier,
    active_materials: active.length(),
    originating_materials: originating,
    unknown_materials: unknown,
    evidence_rate,
    confidence,
    review_required: unknown > 0 || evidence_rate < 100 || confidence < 70,
  }
}

///|
pub fn SupplierSnapshot::quality_label(self : SupplierSnapshot) -> String {
  if self.active_materials == 0 {
    "empty"
  } else if !self.review_required && self.confidence >= 90 {
    "trusted"
  } else if !self.review_required {
    "usable"
  } else if self.unknown_materials > 0 {
    "incomplete"
  } else {
    "review"
  }
}

///|
pub fn SupplierSnapshot::score(self : SupplierSnapshot) -> Int {
  let evidence = self.evidence_rate * 50 / 100
  let confidence = self.confidence * 50 / 100
  if evidence + confidence > 100 {
    100
  } else {
    evidence + confidence
  }
}

///|
pub fn DeclarationLedger::supplier_snapshots(
  self : DeclarationLedger,
  date~ : String,
) -> Array[SupplierSnapshot] {
  let result : Array[SupplierSnapshot] = []
  for supplier in self.suppliers() {
    result.push(self.supplier_snapshot(supplier~, date~))
  }
  result
}

///|
pub fn DeclarationLedger::top_suppliers(
  self : DeclarationLedger,
  date~ : String,
  limit~ : Int,
) -> Array[SupplierSnapshot] {
  let result = self.supplier_snapshots(date~)
  for i in 0..<result.length() {
    for j in (i + 1)..<result.length() {
      if result[j].score() > result[i].score() {
        let value = result[i]
        result[i] = result[j]
        result[j] = value
      }
    }
  }
  let count = if limit < 0 { 0 } else { limit }
  if result.length() <= count {
    return result
  }
  result[:count].to_owned()
}

///|
pub fn DeclarationLedger::region_snapshot(
  self : DeclarationLedger,
  region~ : String,
  date~ : String,
) -> OriginCounts {
  let result = OriginCounts::empty()
  for record in self.records {
    if record.region == region && record.is_active(date) {
      result.active = result.active + 1
      if record.has_evidence() {
        result.with_evidence = result.with_evidence + 1
      }
      match record.origin {
        @core.OriginStatus::Originating =>
          result.originating = result.originating + 1
        @core.OriginStatus::NonOriginating =>
          result.non_originating = result.non_originating + 1
        @core.OriginStatus::Unknown => result.unknown = result.unknown + 1
      }
    }
  }
  result
}

///|
pub fn DeclarationLedger::region_scores(
  self : DeclarationLedger,
  date~ : String,
) -> Array[(String, Int)] {
  let result : Array[(String, Int)] = []
  for record in self.records {
    if record.is_active(date) && record.region != "" {
      let mut known = false
      for index, pair in result {
        let (region, score) = pair
        if region == record.region {
          result[index] = (region, score + record.confidence)
          known = true
        }
      }
      if !known {
        result.push((record.region, record.confidence))
      }
    }
  }
  result
}

///|
pub fn DeclarationLedger::material_risk(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
) -> Int {
  let active = self.active_for(material_id~, date~)
  if active.length() == 0 {
    return 100
  }
  let risk = 100 - self.supplier_quality(supplier=active[0].supplier, date~)
  let conflict = self.conflicts_for(material_id~, date~).length() * 25
  let evidence = self.missing_evidence(material_id~, date~).length() * 20
  let total = risk + conflict + evidence
  if total > 100 {
    100
  } else {
    total
  }
}

///|
pub fn DeclarationLedger::high_risk_materials(
  self : DeclarationLedger,
  date~ : String,
  minimum~ : Int,
) -> Array[(String, Int)] {
  let result : Array[(String, Int)] = []
  for material in self.materials() {
    let risk = self.material_risk(material_id=material, date~)
    if risk >= minimum {
      result.push((material, risk))
    }
  }
  result
}

///|
pub fn DeclarationLedger::quality_report(
  self : DeclarationLedger,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for snapshot in self.supplier_snapshots(date~) {
    result.push(
      snapshot.supplier +
      ":" +
      snapshot.quality_label() +
      ":" +
      snapshot.score().to_string(),
    )
  }
  for _, pair in self.high_risk_materials(date~, minimum=50) {
    let (material, risk) = pair
    result.push("material:" + material + ":risk=" + risk.to_string())
  }
  result
}
