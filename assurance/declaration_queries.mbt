///|
pub fn DeclarationLedger::records_for_supplier_and_material(
  self : DeclarationLedger,
  supplier~ : String,
  material_id~ : String,
) -> Array[DeclarationRecord] {
  let result : Array[DeclarationRecord] = []
  for record in self.records {
    if record.supplier == supplier && record.material_id == material_id {
      result.push(record)
    }
  }
  result
}

///|
pub fn DeclarationLedger::regions_for(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for record in self.active_for(material_id~, date~) {
    if record.region != "" && !result.contains(record.region) {
      result.push(record.region)
    }
  }
  result
}

///|
pub fn DeclarationLedger::evidence_ids_for(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for record in self.active_for(material_id~, date~) {
    for evidence_id in record.evidence_ids {
      if !result.contains(evidence_id) {
        result.push(evidence_id)
      }
    }
  }
  result
}

///|
pub fn DeclarationLedger::best_for(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
) -> DeclarationRecord? {
  let active = self.active_for(material_id~, date~)
  if active.length() == 0 {
    return None
  }
  let mut best = active[0]
  for record in active[1:] {
    if record.confidence > best.confidence {
      best = record
    } else if record.confidence == best.confidence && record.id < best.id {
      best = record
    }
  }
  Some(best)
}

///|
pub fn DeclarationLedger::originating_materials(
  self : DeclarationLedger,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for material in self.materials() {
    if self.origin_status(material_id=material, date~) ==
      @core.OriginStatus::Originating {
      result.push(material)
    }
  }
  result
}

///|
pub fn DeclarationLedger::unknown_materials(
  self : DeclarationLedger,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for material in self.materials() {
    if self.origin_status(material_id=material, date~) ==
      @core.OriginStatus::Unknown {
      result.push(material)
    }
  }
  result
}
