///|
pub(all) struct DeclarationLedger {
  audit_date : String
  mut records : Array[DeclarationRecord]
}

///|
pub fn DeclarationLedger::new(audit_date~ : String) -> DeclarationLedger {
  { audit_date, records: [] }
}

///|
pub fn DeclarationLedger::add(
  self : DeclarationLedger,
  record : DeclarationRecord,
) -> Unit raise DeclarationError {
  for existing in self.records {
    if existing.id == record.id {
      raise DeclarationError::DuplicateId(record.id)
    }
  }
  self.records.push(record)
}

///|
pub fn DeclarationLedger::remove(self : DeclarationLedger, id : String) -> Bool {
  let kept : Array[DeclarationRecord] = []
  let mut removed = false
  for record in self.records {
    if record.id == id {
      removed = true
    } else {
      kept.push(record)
    }
  }
  self.records = kept
  removed
}

///|
pub fn DeclarationLedger::all(
  self : DeclarationLedger,
) -> Array[DeclarationRecord] {
  self.records.copy()
}

///|
pub fn DeclarationLedger::find(
  self : DeclarationLedger,
  id : String,
) -> DeclarationRecord? {
  for record in self.records {
    if record.id == id {
      return Some(record)
    }
  }
  None
}

///|
pub fn DeclarationLedger::active_for(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
) -> Array[DeclarationRecord] {
  let result : Array[DeclarationRecord] = []
  for record in self.records {
    if record.material_id == material_id && record.is_active(date) {
      result.push(record)
    }
  }
  result
}

///|
pub fn DeclarationLedger::active_for_supplier(
  self : DeclarationLedger,
  supplier~ : String,
  date~ : String,
) -> Array[DeclarationRecord] {
  let result : Array[DeclarationRecord] = []
  for record in self.records {
    if record.supplier == supplier && record.is_active(date) {
      result.push(record)
    }
  }
  result
}

///|
pub fn DeclarationLedger::materials(self : DeclarationLedger) -> Array[String] {
  let result : Array[String] = []
  for record in self.records {
    if !result.contains(record.material_id) {
      result.push(record.material_id)
    }
  }
  result
}

///|
pub fn DeclarationLedger::suppliers(self : DeclarationLedger) -> Array[String] {
  let result : Array[String] = []
  for record in self.records {
    if !result.contains(record.supplier) {
      result.push(record.supplier)
    }
  }
  result
}

///|
pub fn DeclarationLedger::count(self : DeclarationLedger) -> Int {
  self.records.length()
}

///|
pub fn DeclarationLedger::audit_date(self : DeclarationLedger) -> String {
  self.audit_date
}

///|
pub fn DeclarationLedger::replace(
  self : DeclarationLedger,
  record : DeclarationRecord,
) -> Bool {
  for index, existing in self.records {
    if existing.id == record.id {
      self.records[index] = record
      return true
    }
  }
  self.records.push(record)
  false
}
