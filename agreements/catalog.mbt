///|
pub(all) struct AgreementCatalog {
  mut entries : Array[RuleSet]
}

///|
pub fn AgreementCatalog::new() -> AgreementCatalog {
  { entries: [] }
}

///|
pub fn AgreementCatalog::register(
  self : AgreementCatalog,
  ruleset : RuleSet,
) -> Unit raise CatalogError {
  if ruleset.agreement_id == "" {
    raise CatalogError::EmptyAgreement(ruleset.version)
  }
  try @core.validate_date(ruleset.effective_date) catch {
    @core.InputError::InvalidDate(value) =>
      raise CatalogError::InvalidDate(value)
    _ => raise CatalogError::InvalidDate(ruleset.effective_date)
  } noraise {
    _ => ()
  }
  let key = ruleset.agreement_id + "@" + ruleset.version
  for existing in self.entries {
    if existing.agreement_id + "@" + existing.version == key {
      raise CatalogError::DuplicateVersion(key)
    }
  }
  self.entries.push(ruleset)
}

///|
pub fn AgreementCatalog::all(self : AgreementCatalog) -> Array[RuleSet] {
  self.entries.copy()
}

///|
pub fn AgreementCatalog::versions(
  self : AgreementCatalog,
  agreement_id~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries {
    if entry.agreement_id == agreement_id {
      result.push(entry.version)
    }
  }
  result
}

///|
pub fn AgreementCatalog::find(
  self : AgreementCatalog,
  agreement_id~ : String,
  version~ : String,
) -> RuleSet? {
  for entry in self.entries {
    if entry.agreement_id == agreement_id && entry.version == version {
      return Some(entry)
    }
  }
  None
}

///|
pub fn AgreementCatalog::effective(
  self : AgreementCatalog,
  agreement_id~ : String,
  date~ : String,
) -> RuleSet {
  let mut selected = RuleSet::empty()
  for entry in self.entries {
    if entry.agreement_id == agreement_id && entry.effective_date <= date {
      if selected.effective_date == "" ||
        entry.effective_date > selected.effective_date ||
        (
          entry.effective_date == selected.effective_date &&
          entry.version > selected.version
        ) {
        selected = entry
      }
    }
  }
  selected
}

///|
pub fn AgreementCatalog::has_gap(
  self : AgreementCatalog,
  agreement_id~ : String,
  date~ : String,
) -> Bool {
  self.effective(agreement_id~, date~).effective_date == ""
}

///|
pub fn AgreementCatalog::latest(
  self : AgreementCatalog,
  agreement_id~ : String,
) -> RuleSet {
  let mut selected = RuleSet::empty()
  for entry in self.entries {
    if entry.agreement_id == agreement_id &&
      (
        selected.effective_date == "" ||
        entry.effective_date > selected.effective_date
      ) {
      selected = entry
    }
  }
  selected
}

///|
pub fn AgreementCatalog::agreement_ids(
  self : AgreementCatalog,
) -> Array[String] {
  let result : Array[String] = []
  for entry in self.entries {
    if !result.contains(entry.agreement_id) {
      result.push(entry.agreement_id)
    }
  }
  result
}

///|
pub fn AgreementCatalog::count(self : AgreementCatalog) -> Int {
  self.entries.length()
}
