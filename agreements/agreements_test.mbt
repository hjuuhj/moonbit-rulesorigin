///|
test "catalog selects effective agreement versions and compares rule changes" {
  let catalog = @agreements.AgreementCatalog::new()
  let old = @agreements.RuleSet::new(
    agreement_id="RCEP",
    version="2026.1",
    effective_date="2026-01-01",
    members=["CN", "JP"],
  )
  try! old.add_rule(
    @agreements.RuleDescriptor::new(
      id="phone-rvc",
      kind="rvc",
      threshold_basis_points=4000,
      formula="build_down",
    ),
  )
  let current = @agreements.RuleSet::new(
    agreement_id="RCEP",
    version="2026.2",
    effective_date="2026-07-01",
    members=["CN", "JP", "KR"],
  )
  try! current.add_rule(
    @agreements.RuleDescriptor::new(
      id="phone-rvc",
      kind="rvc",
      threshold_basis_points=4500,
      formula="build_down",
    ),
  )
  try! current.add_rule(
    @agreements.RuleDescriptor::new(
      id="phone-cts",
      kind="cts",
      threshold_basis_points=0,
      formula="none",
    ),
  )
  try! catalog.register(old)
  try! catalog.register(current)
  inspect(
    catalog.effective(agreement_id="RCEP", date="2026-06-30").version,
    content="2026.1",
  )
  inspect(
    catalog.effective(agreement_id="RCEP", date="2026-08-01").version,
    content="2026.2",
  )
  let diff = catalog.compare(
    agreement_id="RCEP",
    left_version="2026.1",
    right_version="2026.2",
  )
  debug_inspect(diff.added_ids(), content="[\"phone-cts\"]")
  debug_inspect(diff.changed_ids(), content="[\"phone-rvc\"]")
  debug_inspect(diff.member_changes(), content="[\"added:KR\"]")
}

///|
test "catalog rejects duplicate versions and reports date gaps" {
  let catalog = @agreements.AgreementCatalog::new()
  let first = @agreements.RuleSet::new(
    agreement_id="ACME",
    version="1",
    effective_date="2026-01-01",
    members=["CN"],
  )
  let duplicate = @agreements.RuleSet::new(
    agreement_id="ACME",
    version="1",
    effective_date="2026-02-01",
    members=["CN"],
  )
  try! catalog.register(first)
  try catalog.register(duplicate) catch {
    @agreements.CatalogError::DuplicateVersion(id) =>
      inspect(id, content="ACME@1")
    _ => fail("unexpected catalog error")
  } noraise {
    _ => fail("expected duplicate version error")
  }
  inspect(
    catalog.has_gap(agreement_id="ACME", date="2025-12-31"),
    content="true",
  )
  inspect(
    catalog.has_gap(agreement_id="ACME", date="2026-03-01"),
    content="false",
  )
}
