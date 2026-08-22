///|
test "declaration ledger filters validity and diagnoses conflicts" {
  let ledger = @assurance.DeclarationLedger::new(audit_date="2026-06-01")
  let originating = try! @assurance.DeclarationRecord::new(
    id="decl-cn-1",
    supplier="supplier-a",
    material_id="chip",
    origin=@core.OriginStatus::Originating,
    region="CN",
    valid_from="2026-01-01",
    valid_until=Some("2026-12-31"),
    evidence_ids=["ev-1"],
    confidence=90,
  )
  let conflicting = try! @assurance.DeclarationRecord::new(
    id="decl-jp-1",
    supplier="supplier-b",
    material_id="chip",
    origin=@core.OriginStatus::NonOriginating,
    region="JP",
    valid_from="2026-05-01",
    valid_until=Some("2026-08-31"),
    evidence_ids=["ev-2"],
    confidence=80,
  )
  let expired = try! @assurance.DeclarationRecord::new(
    id="decl-old",
    supplier="supplier-c",
    material_id="chip",
    origin=@core.OriginStatus::Originating,
    region="CN",
    valid_from="2025-01-01",
    valid_until=Some("2025-12-31"),
    evidence_ids=[],
    confidence=40,
  )
  try! ledger.add(originating)
  try! ledger.add(conflicting)
  try! ledger.add(expired)
  inspect(
    ledger.active_for(material_id="chip", date="2026-06-01").length(),
    content="2",
  )
  inspect(
    ledger.conflicts_for(material_id="chip", date="2026-06-01").length(),
    content="1",
  )
  inspect(
    ledger.issues_for(material_id="chip", date="2026-06-01").length(),
    content="1",
  )
  inspect(
    ledger.coverage_for(material_id="chip", date="2026-06-01"),
    content="true",
  )
}

///|
test "declaration ledger rejects duplicate ids and invalid periods" {
  let ledger = @assurance.DeclarationLedger::new(audit_date="2026-06-01")
  let record = try! @assurance.DeclarationRecord::new(
    id="decl-1",
    supplier="supplier-a",
    material_id="wire",
    origin=@core.OriginStatus::Unknown,
    region="",
    valid_from="2026-01-01",
    valid_until=None,
    evidence_ids=[],
    confidence=0,
  )
  try! ledger.add(record)
  try ledger.add(record) catch {
    @assurance.DeclarationError::DuplicateId(id) =>
      inspect(id, content="decl-1")
    _ => fail("unexpected declaration error")
  } noraise {
    _ => fail("expected duplicate declaration error")
  }
  try
    @assurance.DeclarationRecord::new(
      id="bad-period",
      supplier="supplier-a",
      material_id="wire",
      origin=@core.OriginStatus::Unknown,
      region="",
      valid_from="2027-01-01",
      valid_until=Some("2026-01-01"),
      evidence_ids=[],
      confidence=50,
    )
  catch {
    @assurance.DeclarationError::InvalidPeriod(_, _) => ()
    _ => fail("unexpected period error")
  } noraise {
    _ => fail("expected invalid period error")
  }
}

///|
test "declaration quality queries expose supplier and region readiness" {
  let ledger = @assurance.DeclarationLedger::new(audit_date="2026-06-01")
  try! ledger.add(
    try! @assurance.DeclarationRecord::new(
      id="decl-ready",
      supplier="supplier-a",
      material_id="board",
      origin=@core.OriginStatus::Originating,
      region="CN",
      valid_from="2026-01-01",
      valid_until=None,
      evidence_ids=["ev-ready"],
      confidence=95,
    ),
  )
  try! ledger.add(
    try! @assurance.DeclarationRecord::new(
      id="decl-weak",
      supplier="supplier-a",
      material_id="wire",
      origin=@core.OriginStatus::Unknown,
      region="JP",
      valid_from="2026-01-01",
      valid_until=None,
      evidence_ids=[],
      confidence=20,
    ),
  )
  inspect(
    ledger.supplier_quality(supplier="supplier-a", date="2026-06-01"),
    content="57",
  )
  inspect(
    ledger.materials_by_region(region="CN", date="2026-06-01").length(),
    content="1",
  )
  inspect(ledger.export_rows(date="2026-06-01").length(), content="2")
  inspect(ledger.status_counts(date="2026-06-01").unknown, content="1")
}

///|
test "declaration timeline reports expiration and coverage gaps" {
  let ledger = @assurance.DeclarationLedger::new(audit_date="2026-06-01")
  try! ledger.add(
    try! @assurance.DeclarationRecord::new(
      id="decl-short",
      supplier="supplier-a",
      material_id="motor",
      origin=@core.OriginStatus::Originating,
      region="CN",
      valid_from="2026-01-01",
      valid_until=Some("2026-03-31"),
      evidence_ids=["ev-1"],
      confidence=80,
    ),
  )
  inspect(ledger.expiring_before(date="2026-04-01").length(), content="1")
  inspect(
    ledger
    .coverage_gaps(material_id="motor", dates=["2026-03-01", "2026-04-01"])
    .length(),
    content="1",
  )
}

///|
test "declaration risk register prioritizes missing evidence" {
  let ledger = @assurance.DeclarationLedger::new(audit_date="2026-06-01")
  try! ledger.add(
    try! @assurance.DeclarationRecord::new(
      id="risk-1",
      supplier="supplier-a",
      material_id="motor",
      origin=@core.OriginStatus::Unknown,
      region="CN",
      valid_from="2026-01-01",
      valid_until=None,
      evidence_ids=[],
      confidence=20,
    ),
  )
  try! ledger.add(
    try! @assurance.DeclarationRecord::new(
      id="ready-1",
      supplier="supplier-b",
      material_id="board",
      origin=@core.OriginStatus::Originating,
      region="CN",
      valid_from="2026-01-01",
      valid_until=None,
      evidence_ids=["ev-1"],
      confidence=95,
    ),
  )
  let register = ledger.risk_register(date="2026-06-01")
  inspect(register.length(), content="2")
  inspect(register[0].material, content="motor")
  inspect(register[0].band(), content="critical")
  inspect(ledger.prioritized_materials(date="2026-06-01")[0], content="motor")
  inspect(ledger.coverage_ratio(date="2026-06-01"), content="50")
}

///|
test "declaration rejects malformed calendar dates" {
  try
    @assurance.DeclarationRecord::new(
      id="bad-date",
      supplier="supplier-a",
      material_id="chip",
      origin=@core.OriginStatus::Originating,
      region="CN",
      valid_from="2026-99-99",
      valid_until=None,
      evidence_ids=[],
      confidence=80,
    )
  catch {
    @assurance.DeclarationError::InvalidDate(value) =>
      inspect(value, content="2026-99-99")
    _ => fail("unexpected declaration error")
  } noraise {
    _ => fail("expected invalid date error")
  }
}
