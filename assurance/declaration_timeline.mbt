///|
pub(all) struct DeclarationInterval {
  declaration_id : String
  material_id : String
  start_date : String
  end_date : String?
  supplier : String
} derive(Debug, Eq)

///|
pub fn DeclarationInterval::contains(
  self : DeclarationInterval,
  date : String,
) -> Bool {
  if date < self.start_date {
    return false
  }
  match self.end_date {
    Some(value) => date <= value
    None => true
  }
}

///|
pub fn DeclarationInterval::overlaps(
  self : DeclarationInterval,
  other : DeclarationInterval,
) -> Bool {
  if self.material_id != other.material_id {
    return false
  }
  let self_end = match self.end_date {
    Some(value) => value
    None => "9999-12-31"
  }
  let other_end = match other.end_date {
    Some(value) => value
    None => "9999-12-31"
  }
  self.start_date <= other_end && other.start_date <= self_end
}

///|
pub fn DeclarationInterval::label(self : DeclarationInterval) -> String {
  self.declaration_id + ":" + self.material_id + ":" + self.start_date
}

///|
pub fn DeclarationLedger::intervals(
  self : DeclarationLedger,
) -> Array[DeclarationInterval] {
  let result : Array[DeclarationInterval] = []
  for record in self.records {
    result.push({
      declaration_id: record.id,
      material_id: record.material_id,
      start_date: record.valid_from,
      end_date: record.valid_until,
      supplier: record.supplier,
    })
  }
  result
}

///|
pub fn DeclarationLedger::expiring_before(
  self : DeclarationLedger,
  date~ : String,
) -> Array[DeclarationRecord] {
  let result : Array[DeclarationRecord] = []
  for record in self.records {
    match record.valid_until {
      Some(value) if value < date => result.push(record)
      _ => ()
    }
  }
  result
}

///|
pub fn DeclarationLedger::coverage_gaps(
  self : DeclarationLedger,
  material_id~ : String,
  dates~ : Array[String],
) -> Array[String] {
  let result : Array[String] = []
  for date in dates {
    if self.active_for(material_id~, date~).length() == 0 {
      result.push(date)
    }
  }
  result
}

///|
pub fn DeclarationLedger::overlap_pairs(
  self : DeclarationLedger,
  material_id~ : String,
) -> Array[(String, String)] {
  let intervals = self.intervals()
  let result : Array[(String, String)] = []
  for i in 0..<intervals.length() {
    for j in (i + 1)..<intervals.length() {
      if intervals[i].material_id == material_id &&
        intervals[i].overlaps(intervals[j]) {
        result.push((intervals[i].declaration_id, intervals[j].declaration_id))
      }
    }
  }
  result
}

///|
pub fn DeclarationLedger::active_on_every(
  self : DeclarationLedger,
  material_id~ : String,
  dates~ : Array[String],
) -> Bool {
  self.coverage_gaps(material_id~, dates~).length() == 0
}

///|
pub fn DeclarationLedger::timeline_for(
  self : DeclarationLedger,
  material_id~ : String,
) -> Array[DeclarationInterval] {
  let result : Array[DeclarationInterval] = []
  for interval in self.intervals() {
    if interval.material_id == material_id {
      result.push(interval)
    }
  }
  result
}

///|
pub fn DeclarationLedger::suppliers_during(
  self : DeclarationLedger,
  material_id~ : String,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for interval in self.timeline_for(material_id~) {
    if interval.contains(date) && !result.contains(interval.supplier) {
      result.push(interval.supplier)
    }
  }
  result
}
