///|
pub(all) struct OriginCounts {
  mut originating : Int
  mut non_originating : Int
  mut unknown : Int
  mut active : Int
  mut with_evidence : Int
} derive(Debug, Eq)

///|
pub fn OriginCounts::empty() -> OriginCounts {
  {
    originating: 0,
    non_originating: 0,
    unknown: 0,
    active: 0,
    with_evidence: 0,
  }
}

///|
pub fn DeclarationLedger::status_counts(
  self : DeclarationLedger,
  date~ : String,
) -> OriginCounts {
  let result = OriginCounts::empty()
  for record in self.records {
    if record.is_active(date) {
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
pub fn DeclarationLedger::materials_by_region(
  self : DeclarationLedger,
  region~ : String,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for record in self.records {
    if record.region == region &&
      record.is_active(date) &&
      !result.contains(record.material_id) {
      result.push(record.material_id)
    }
  }
  result
}

///|
pub fn DeclarationLedger::regions_by_supplier(
  self : DeclarationLedger,
  supplier~ : String,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for record in self.records {
    if record.supplier == supplier &&
      record.is_active(date) &&
      record.region != "" &&
      !result.contains(record.region) {
      result.push(record.region)
    }
  }
  result
}

///|
pub fn DeclarationLedger::supplier_quality(
  self : DeclarationLedger,
  supplier~ : String,
  date~ : String,
) -> Int {
  let mut total = 0
  let mut count = 0
  for record in self.records {
    if record.supplier == supplier && record.is_active(date) {
      total = total + record.confidence
      count = count + 1
    }
  }
  if count == 0 {
    0
  } else {
    total / count
  }
}

///|
pub fn DeclarationLedger::supplier_evidence_rate(
  self : DeclarationLedger,
  supplier~ : String,
  date~ : String,
) -> Int {
  let mut total = 0
  let mut covered = 0
  for record in self.records {
    if record.supplier == supplier && record.is_active(date) {
      total = total + 1
      if record.has_evidence() {
        covered = covered + 1
      }
    }
  }
  if total == 0 {
    0
  } else {
    covered * 100 / total
  }
}

///|
pub fn DeclarationLedger::ready_suppliers(
  self : DeclarationLedger,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for supplier in self.suppliers() {
    if self.supplier_evidence_rate(supplier~, date~) == 100 &&
      self.supplier_quality(supplier~, date~) >= 70 {
      result.push(supplier)
    }
  }
  result
}

///|
pub fn DeclarationLedger::review_suppliers(
  self : DeclarationLedger,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for supplier in self.suppliers() {
    if !self.ready_suppliers(date~).contains(supplier) {
      result.push(supplier)
    }
  }
  result
}

///|
pub fn OriginCounts::originating_rate(self : OriginCounts) -> Int {
  if self.active == 0 {
    0
  } else {
    self.originating * 100 / self.active
  }
}

///|
pub fn OriginCounts::evidence_rate(self : OriginCounts) -> Int {
  if self.active == 0 {
    0
  } else {
    self.with_evidence * 100 / self.active
  }
}

///|
pub fn OriginCounts::is_complete(self : OriginCounts) -> Bool {
  self.active > 0 && self.unknown == 0 && self.with_evidence == self.active
}
