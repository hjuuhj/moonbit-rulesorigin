///|
fn same_origin(left : DeclarationRecord, right : DeclarationRecord) -> Bool {
  left.origin == right.origin && left.region == right.region
}

///|
pub fn DeclarationLedger::expired(
  self : DeclarationLedger,
  date~ : String,
) -> Array[DeclarationRecord] {
  let result : Array[DeclarationRecord] = []
  for record in self.records {
    if !record.is_active(date) && record.valid_from < date {
      result.push(record)
    }
  }
  result
}

///|
pub fn DeclarationLedger::missing_evidence(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
) -> Array[DeclarationRecord] {
  let result : Array[DeclarationRecord] = []
  for record in self.active_for(material_id~, date~) {
    if !record.has_evidence() {
      result.push(record)
    }
  }
  result
}

///|
pub fn DeclarationLedger::low_confidence(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
  minimum~ : Int,
) -> Array[DeclarationRecord] {
  let result : Array[DeclarationRecord] = []
  for record in self.active_for(material_id~, date~) {
    if record.confidence < minimum {
      result.push(record)
    }
  }
  result
}

///|
pub fn DeclarationLedger::has_originating(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
) -> Bool {
  for record in self.active_for(material_id~, date~) {
    if record.origin == @core.OriginStatus::Originating {
      return true
    }
  }
  false
}

///|
pub fn DeclarationLedger::has_non_originating(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
) -> Bool {
  for record in self.active_for(material_id~, date~) {
    if record.origin == @core.OriginStatus::NonOriginating {
      return true
    }
  }
  false
}

///|
pub fn DeclarationLedger::consistent_for(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
) -> Bool {
  let active = self.active_for(material_id~, date~)
  if active.length() < 2 {
    return true
  }
  let first = active[0]
  for record in active[1:] {
    if !same_origin(first, record) {
      return false
    }
  }
  true
}

///|
pub fn DeclarationLedger::coverage_for(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
) -> Bool {
  self.active_for(material_id~, date~).length() > 0
}

///|
pub fn DeclarationLedger::origin_status(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
) -> @core.OriginStatus {
  let active = self.active_for(material_id~, date~)
  if active.length() == 0 {
    return @core.OriginStatus::Unknown
  }
  if !self.consistent_for(material_id~, date~) {
    return @core.OriginStatus::Unknown
  }
  let mut result = @core.OriginStatus::Unknown
  for record in active {
    match record.origin {
      @core.OriginStatus::Originating =>
        result = @core.OriginStatus::Originating
      @core.OriginStatus::NonOriginating =>
        result = @core.OriginStatus::NonOriginating
      @core.OriginStatus::Unknown => ()
    }
  }
  result
}
