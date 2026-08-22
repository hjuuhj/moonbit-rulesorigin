///|
pub(all) struct CatalogSummary {
  agreements : Int
  versions : Int
  rules : Int
  members : Int
  effective_dates : Int
} derive(Debug, Eq)

///|
pub fn AgreementCatalog::summary(self : AgreementCatalog) -> CatalogSummary {
  let mut rules = 0
  let mut members = 0
  let dates : Array[String] = []
  for entry in self.entries {
    rules = rules + entry.rule_count()
    members = members + entry.member_count()
    if !dates.contains(entry.effective_date) {
      dates.push(entry.effective_date)
    }
  }
  {
    agreements: self.agreement_ids().length(),
    versions: self.entries.length(),
    rules,
    members,
    effective_dates: dates.length(),
  }
}

///|
pub fn CatalogSummary::is_empty(self : CatalogSummary) -> Bool {
  self.versions == 0
}

///|
pub fn CatalogSummary::rule_density(self : CatalogSummary) -> Int {
  if self.versions == 0 {
    0
  } else {
    self.rules / self.versions
  }
}

///|
pub fn CatalogSummary::message(self : CatalogSummary) -> String {
  if self.versions == 0 {
    return "agreement catalog is empty"
  }
  "agreement catalog contains " + self.versions.to_string() + " versions"
}
