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

///|
test "catalog compatibility and coverage queries are deterministic" {
  let catalog = @agreements.AgreementCatalog::new()
  let first = @agreements.RuleSet::new(
    agreement_id="TRADE",
    version="1",
    effective_date="2026-01-01",
    members=["CN", "JP"],
  )
  try! first.add_rule(
    @agreements.RuleDescriptor::new(
      id="rvc",
      kind="rvc",
      threshold_basis_points=4000,
    ),
  )
  try! catalog.register(first)
  let second = @agreements.RuleSet::new(
    agreement_id="TRADE",
    version="2",
    effective_date="2026-04-01",
    members=["CN", "JP", "KR"],
  )
  try! second.add_rule(
    @agreements.RuleDescriptor::new(
      id="rvc",
      kind="rvc",
      threshold_basis_points=4000,
    ),
  )
  try! second.add_rule(@agreements.RuleDescriptor::new(id="cth", kind="cth"))
  try! catalog.register(second)
  let compatibility = catalog.compatibility(
    agreement_id="TRADE",
    version="2",
    required_members=["CN", "KR"],
    required_rule_kinds=["rvc", "cth"],
  )
  inspect(compatibility.compatible, content="true")
  inspect(compatibility.missing_members.length(), content="0")
  inspect(
    catalog.rule_coverage(agreement_id="TRADE", version="2", kind="rvc"),
    content="1",
  )
  inspect(
    catalog.next_effective_date(agreement_id="TRADE", date="2026-01-01"),
    content="2026-04-01",
  )
}

///|
test "catalog validation catches unpublishable rule sets" {
  let catalog = @agreements.AgreementCatalog::new()
  let ruleset = @agreements.RuleSet::new(
    agreement_id="BAD",
    version="1",
    effective_date="2026-01-01",
    members=[],
  )
  try! catalog.register(ruleset)
  let issues = catalog.validation_issues()
  inspect(issues.length(), content="2")
  inspect(catalog.errors().length(), content="1")
  inspect(catalog.is_publishable(), content="false")
}

///|
test "catalog release plan explains compatibility and next actions" {
  let catalog = @agreements.AgreementCatalog::new()
  let ruleset = @agreements.RuleSet::new(
    agreement_id="TRADE",
    version="2",
    effective_date="2026-07-01",
    members=["CN", "JP"],
  )
  try! ruleset.add_rule(@agreements.RuleDescriptor::new(id="rvc", kind="rvc"))
  try! catalog.register(ruleset)
  let plan = catalog.release_plan(agreement_id="TRADE")
  inspect(plan.latest_version, content="2")
  inspect(plan.checks.length(), content="3")
  inspect(plan.is_ready(), content="true")
  inspect(plan.action_lines()[0], content="publish:TRADE@2")
}

///|
test "catalog snapshot counts versions members and rule kinds" {
  let catalog = @agreements.AgreementCatalog::new()
  let ruleset = @agreements.RuleSet::new(
    agreement_id="TRADE",
    version="1",
    effective_date="2026-01-01",
    members=["CN", "JP"],
  )
  try! ruleset.add_rule(@agreements.RuleDescriptor::new(id="rvc", kind="rvc"))
  try! ruleset.add_rule(@agreements.RuleDescriptor::new(id="cth", kind="cth"))
  try! catalog.register(ruleset)
  let snapshot = catalog.snapshot()
  inspect(snapshot.agreement_count, content="1")
  inspect(snapshot.member_count, content="2")
  inspect(snapshot.rule_count, content="2")
  inspect(snapshot.is_consistent(), content="true")
  inspect(catalog.semantic_fingerprint().length() > 0, content="true")
}

///|
test "catalog detects same-day versions and resolves them deterministically" {
  let catalog = @agreements.AgreementCatalog::new()
  let first = @agreements.RuleSet::new(
    agreement_id="TRADE",
    version="1",
    effective_date="2026-01-01",
    members=["CN"],
  )
  let second = @agreements.RuleSet::new(
    agreement_id="TRADE",
    version="2",
    effective_date="2026-01-01",
    members=["CN"],
  )
  try! catalog.register(first)
  try! catalog.register(second)
  inspect(catalog.has_overlapping_dates(agreement_id="TRADE"), content="true")
  inspect(
    catalog.effective(agreement_id="TRADE", date="2026-01-02").version,
    content="2",
  )
  inspect(
    catalog.version_at_or_after(agreement_id="TRADE", date="2026-01-01"),
    content="2",
  )
}

///|
test "catalog rejects malformed calendar dates" {
  let catalog = @agreements.AgreementCatalog::new()
  let bad = @agreements.RuleSet::new(
    agreement_id="TRADE",
    version="1",
    effective_date="2026-99-99",
    members=["CN"],
  )
  try catalog.register(bad) catch {
    @agreements.CatalogError::InvalidDate(value) =>
      inspect(value, content="2026-99-99")
    _ => fail("unexpected catalog error")
  } noraise {
    _ => fail("expected invalid date error")
  }
}
