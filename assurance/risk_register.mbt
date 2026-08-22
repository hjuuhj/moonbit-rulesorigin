///|
pub(all) struct MaterialRisk {
  material : String
  active_records : Int
  issue_count : Int
  evidence_rate : Int
  confidence : Int
  score : Int
} derive(Debug, Eq)

///|
pub fn MaterialRisk::band(self : MaterialRisk) -> String {
  if self.score >= 75 {
    "critical"
  } else if self.score >= 50 {
    "high"
  } else if self.score >= 25 {
    "watch"
  } else {
    "low"
  }
}

///|
pub fn MaterialRisk::is_actionable(self : MaterialRisk) -> Bool {
  self.score >= 25 || self.issue_count > 0
}

///|
pub fn MaterialRisk::label(self : MaterialRisk) -> String {
  self.material + ":" + self.band() + ":" + self.score.to_string()
}

///|
fn risk_score(active : Array[DeclarationRecord], issues : Int) -> Int {
  if active.length() == 0 {
    return 100
  }
  let mut score = issues * 35
  let mut confidence = 0
  let mut missing_evidence = 0
  for record in active {
    confidence = confidence + record.confidence
    if !record.has_evidence() {
      missing_evidence = missing_evidence + 1
    }
    if record.origin == @core.OriginStatus::Unknown {
      score = score + 25
    }
  }
  score = score + missing_evidence * 25
  let average = confidence / active.length()
  if average < 70 {
    score = score + (70 - average) / 2
  }
  if score > 100 {
    100
  } else {
    score
  }
}

///|
pub fn DeclarationLedger::material_risk_profile(
  self : DeclarationLedger,
  material~ : String,
  date~ : String,
) -> MaterialRisk {
  let active = self.active_for(material_id=material, date~)
  let issues = self.issues_for(material_id=material, date~)
  let mut confidence = 0
  let mut covered = 0
  for record in active {
    confidence = confidence + record.confidence
    if record.has_evidence() {
      covered = covered + 1
    }
  }
  let average = if active.length() == 0 {
    0
  } else {
    confidence / active.length()
  }
  let evidence_rate = if active.length() == 0 {
    0
  } else {
    covered * 100 / active.length()
  }
  {
    material,
    active_records: active.length(),
    issue_count: issues.length(),
    evidence_rate,
    confidence: average,
    score: risk_score(active, issues.length()),
  }
}

///|
pub fn DeclarationLedger::risk_register(
  self : DeclarationLedger,
  date~ : String,
) -> Array[MaterialRisk] {
  let result : Array[MaterialRisk] = []
  for material in self.materials() {
    result.push(self.material_risk_profile(material~, date~))
  }
  for i in 0..<result.length() {
    for j in (i + 1)..<result.length() {
      if result[j].score > result[i].score {
        let item = result[i]
        result[i] = result[j]
        result[j] = item
      }
    }
  }
  result
}

///|
pub fn DeclarationLedger::prioritized_materials(
  self : DeclarationLedger,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for risk in self.risk_register(date~) {
    result.push(risk.material)
  }
  result
}

///|
pub fn DeclarationLedger::coverage_ratio(
  self : DeclarationLedger,
  date~ : String,
) -> Int {
  let materials = self.materials()
  if materials.length() == 0 {
    0
  } else {
    self.ready_materials(date~).length() * 100 / materials.length()
  }
}

///|
pub fn DeclarationLedger::risk_lines(
  self : DeclarationLedger,
  date~ : String,
) -> Array[String] {
  let result : Array[String] = []
  for risk in self.risk_register(date~) {
    result.push(
      risk.material +
      "|band=" +
      risk.band() +
      "|score=" +
      risk.score.to_string() +
      "|evidence=" +
      risk.evidence_rate.to_string() +
      "|confidence=" +
      risk.confidence.to_string(),
    )
  }
  result
}

///|
pub fn DeclarationLedger::has_critical_risk(
  self : DeclarationLedger,
  date~ : String,
) -> Bool {
  for risk in self.risk_register(date~) {
    if risk.band() == "critical" {
      return true
    }
  }
  false
}

///|
pub fn DeclarationLedger::risk_summary(
  self : DeclarationLedger,
  date~ : String,
) -> String {
  let risks = self.risk_register(date~)
  if risks.length() == 0 {
    return "risk-register:empty"
  }
  let critical = risks.filter(fn(risk) { risk.band() == "critical" }).length()
  let high = risks.filter(fn(risk) { risk.band() == "high" }).length()
  "risk-register:materials=" +
  risks.length().to_string() +
  ";critical=" +
  critical.to_string() +
  ";high=" +
  high.to_string()
}
