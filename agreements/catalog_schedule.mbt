///|
pub fn AgreementCatalog::next_effective_date(
  self : AgreementCatalog,
  agreement_id~ : String,
  date~ : String,
) -> String {
  let mut selected = ""
  for entry in self.entries {
    if entry.agreement_id == agreement_id &&
      entry.effective_date > date &&
      (selected == "" || entry.effective_date < selected) {
      selected = entry.effective_date
    }
  }
  selected
}

///|
pub fn AgreementCatalog::previous_effective_date(
  self : AgreementCatalog,
  agreement_id~ : String,
  date~ : String,
) -> String {
  let mut selected = ""
  for entry in self.entries {
    if entry.agreement_id == agreement_id &&
      entry.effective_date < date &&
      (selected == "" || entry.effective_date > selected) {
      selected = entry.effective_date
    }
  }
  selected
}

///|
pub fn AgreementCatalog::effective_dates(
  self : AgreementCatalog,
  agreement_id~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries {
    if entry.agreement_id == agreement_id &&
      !result.contains(entry.effective_date) {
      result.push(entry.effective_date)
    }
  }
  result
}

///|
pub fn AgreementCatalog::has_overlapping_dates(
  self : AgreementCatalog,
  agreement_id~ : String,
) -> Bool {
  let dates = self.effective_dates(agreement_id~)
  for i in 0..<dates.length() {
    for j in (i + 1)..<dates.length() {
      if dates[i] == dates[j] {
        return true
      }
    }
  }
  false
}

///|
pub fn AgreementCatalog::version_at_or_before(
  self : AgreementCatalog,
  agreement_id~ : String,
  date~ : String,
) -> String {
  self.effective(agreement_id~, date~).version
}

///|
pub fn AgreementCatalog::version_at_or_after(
  self : AgreementCatalog,
  agreement_id~ : String,
  date~ : String,
) -> String {
  let mut selected = ""
  let mut selected_date = ""
  for entry in self.entries {
    if entry.agreement_id == agreement_id &&
      entry.effective_date >= date &&
      (selected == "" || entry.effective_date < selected_date) {
      selected = entry.version
      selected_date = entry.effective_date
    }
  }
  selected
}
