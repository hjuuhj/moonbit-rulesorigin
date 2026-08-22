# RulesOrigin Acceptance Expansion Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax.

**Goal:** Expand the local `moonbit-rulesorigin` implementation with real reusable domain behavior, boundary tests, reproducible benchmark fixtures, mature documentation, and verified CI while exceeding 8,000 tracked non-blank production MoonBit lines.

**Architecture:** Add four independent public packages around the existing core: `assurance` for declaration lifecycle and conflict diagnosis, `agreements` for versioned rule catalogs and diffs, `planning` for procurement substitution and sensitivity scenarios, and `audit` for explainable reports and deterministic benchmark summaries. Existing `core`, `rules`, `evaluate`, `codec`, and `cli` remain the compatibility path; new packages depend inward only and do not modify the proposal.

**Tech Stack:** MoonBit stable CLI already installed locally (`moon 0.1.20260814`), `moon.mod`/`moon.pkg`, MoonBit standard library only, Apache-2.0, native/wasm-gc/js/wasm checks, GitHub Actions workflow.

## Global Constraints

- `docs/competition/申报书.md` is read-only, never staged, and never counted as source.
- No GitHub/GitLink push and no Mooncakes publication in this continuation.
- Production scale is measured from Git-tracked `.mbt` files, excluding `_build`, generated interfaces, and `*_test.mbt`/`*_wbtest.mbt`; report both physical and non-blank lines.
- Every new public behavior receives a failing boundary test before implementation and a passing targeted test after implementation.
- No filler APIs: each type models declaration evidence, agreement lifecycle, scenario analysis, report traceability, or benchmark data used by tests/examples.
- Preserve existing public APIs and keep the existing JSON/JSONL CLI deterministic.

---

### Task 1: Declaration assurance ledger

**Files:**
- Create: `assurance/moon.pkg`
- Create: `assurance/declaration_types.mbt`, `assurance/declaration_ledger.mbt`, `assurance/declaration_validity.mbt`, `assurance/declaration_conflicts.mbt`, `assurance/declaration_queries.mbt`, `assurance/declaration_summary.mbt`
- Test first: `assurance/assurance_test.mbt`

**Interfaces:** `DeclarationRecord::new`, `DeclarationLedger::new`, `DeclarationLedger::add`, `DeclarationLedger::active_for`, `DeclarationLedger::conflicts_for`, `DeclarationLedger::coverage_for`, `DeclarationLedger::summary`.

- [ ] Write tests for valid-date filtering, expired declarations, overlapping conflicting declarations, missing evidence, supplier/material mismatch, duplicate IDs, and deterministic summary counts.
- [ ] Run `moon test assurance --deny-warn`; confirm the test fails because the package and public types do not exist.
- [ ] Implement typed declaration records with inclusive validity windows, evidence status, provenance, conflict categories, severity, and deterministic issue ordering.
- [ ] Run `moon fmt`, `moon check assurance --deny-warn`, and `moon test assurance --deny-warn`; require all assurance tests to pass.
- [ ] Commit locally as `feat(assurance): add declaration lifecycle diagnostics`.

### Task 2: Agreement catalog and version comparison

**Files:**
- Create: `agreements/moon.pkg`
- Create: `agreements/catalog_types.mbt`, `agreements/catalog.mbt`, `agreements/ruleset_types.mbt`, `agreements/ruleset_queries.mbt`, `agreements/ruleset_compare.mbt`, `agreements/effective_date.mbt`, `agreements/catalog_summary.mbt`
- Test first: `agreements/agreements_test.mbt`

**Interfaces:** `RuleSet::new`, `RuleSet::add_rule`, `RuleSet::rule`, `AgreementCatalog::register`, `AgreementCatalog::effective`, `AgreementCatalog::compare`, `RuleSetDiff::changed_ids`, `AgreementCatalog::summary`.

- [ ] Write tests for effective-date selection, gaps between versions, duplicate version registration, changed/added/removed rule IDs, member-region changes, and stable diff output.
- [ ] Run the targeted tests and confirm expected missing-API failures.
- [ ] Implement catalog/version/rule metadata, date comparison using validated ISO dates, and diff classification without network or hidden defaults.
- [ ] Run `moon fmt`, `moon check agreements --deny-warn`, and targeted tests.
- [ ] Commit locally as `feat(agreements): add versioned rule catalog and diffs`.

### Task 3: Procurement scenarios and sensitivity analysis

**Files:**
- Create: `planning/moon.pkg`
- Create: `planning/scenario_types.mbt`, `planning/scenario.mbt`, `planning/substitution.mbt`, `planning/constraints.mbt`, `planning/sensitivity_types.mbt`, `planning/sensitivity.mbt`, `planning/ranking.mbt`, `planning/plan_summary.mbt`
- Test first: `planning/planning_test.mbt`

**Interfaces:** `Scenario::new`, `Scenario::with_material`, `Substitution::new`, `Scenario::apply`, `Scenario::violations`, `SensitivityAnalysis::run`, `SensitivityAnalysis::ranked`, `PlanSummary::from_results`.

- [ ] Write tests for no-op scenarios, missing candidate materials, negative cost changes, region membership constraints, threshold-preserving substitutions, threshold-breaking substitutions, tied ranking, and empty candidate sets.
- [ ] Run targeted tests and confirm missing-API failures.
- [ ] Implement deterministic scenario application over material facts, explicit constraint violations, before/after RVC values, risk categories, and stable ranking by qualification then cost then ID.
- [ ] Run `moon fmt`, `moon check planning --deny-warn`, and targeted tests.
- [ ] Commit locally as `feat(planning): add procurement sensitivity analysis`.

### Task 4: Explainable audit reports

**Files:**
- Create: `audit/moon.pkg`
- Create: `audit/audit_types.mbt`, `audit/audit_entries.mbt`, `audit/audit_builder.mbt`, `audit/audit_queries.mbt`, `audit/audit_summary.mbt`, `audit/audit_render.mbt`, `audit/audit_filters.mbt`
- Test first: `audit/audit_test.mbt`

**Interfaces:** `AuditTrail::new`, `AuditTrail::record`, `AuditTrail::from_decision`, `AuditTrail::filter`, `AuditTrail::by_subject`, `AuditReport::summary`, `AuditReport::render_text`, `AuditReport::missing_actions`.

- [ ] Write tests for decision-to-entry conversion, evidence grouping, missing-action extraction, chronological ordering, status counts, empty reports, and text rendering stability.
- [ ] Run targeted tests and confirm missing-API failures.
- [ ] Implement immutable-style report snapshots, rule/material/process subjects, evidence references, action recommendations, and a stable text renderer suitable for CLI logs.
- [ ] Run `moon fmt`, `moon check audit --deny-warn`, and targeted tests.
- [ ] Commit locally as `feat(audit): add explainable decision reports`.

### Task 5: Deterministic benchmark fixtures and public integration helpers

**Files:**
- Create: `benchmarks/moon.pkg`
- Create: `benchmarks/fixture_types.mbt`, `benchmarks/fixture_catalog.mbt`, `benchmarks/fixture_builders.mbt`, `benchmarks/benchmark_metrics.mbt`, `benchmarks/benchmark_cases.mbt`, `benchmarks/benchmark_summary.mbt`
- Test first: `benchmarks/benchmarks_test.mbt`
- Modify: `README.mbt.md`, `README.md`, `docs/api/cli-contract.md`

**Interfaces:** `BenchmarkCase::new`, `BenchmarkFixture::small`, `BenchmarkFixture::deep_bom`, `BenchmarkFixture::boundary_rvc`, `BenchmarkRunner::run`, `BenchmarkSummary::throughput`, `BenchmarkSummary::render`.

- [ ] Write tests that assert fixture sizes, exact expected decision statuses, deterministic operation counts, zero-error cases, and stable rendered benchmark summaries.
- [ ] Run targeted tests and confirm missing-API failures.
- [ ] Implement fixed, inspectable benchmark datasets and counters; report operations and elapsed ticks only when supplied by the caller, without inventing machine-dependent timings.
- [ ] Integrate README examples and document the difference between reproducible operation counts and machine-specific wall-clock measurements.
- [ ] Run `moon fmt`, `moon check benchmarks --deny-warn`, and targeted tests.
- [ ] Commit locally as `test(benchmarks): add reproducible acceptance fixtures`.

### Task 6: Scale audit, CI hardening, and repository self-check

**Files:**
- Modify: `.github/workflows/check.yml`, `scripts/verify_acceptance.ps1`, `README.mbt.md`, `README.md`, `CHANGELOG.md`, `docs/competition/osc2026-self-audit.md`, `findings.md`, `progress.md`, `task_plan.md`
- Create: `scripts/count_moonbit_source.ps1`, `docs/benchmarks/acceptance-fixtures.md`

- [ ] Add the counting script with explicit tracked-file filtering and machine-readable physical/non-blank totals; prove the proposal is excluded.
- [ ] Run the script before any claim and record its result in the progress log and benchmark documentation.
- [ ] Verify supported local commands: `moon version --all`, `moon fmt --check`, `moon check --target all --deny-warn`, `moon test --target all --deny-warn`, `moon build cmd/rulesorigin --target native`, `moon info`, generated-interface diff, and acceptance smoke test.
- [ ] Update CI only with commands supported by the installed stable toolchain; retain three OSes, `moon update`, format/info diff gates, all-target checks/tests, native build, and smoke test.
- [ ] Run the public self-check checklist against structure, README, LICENSE, history, default branch, CI, source scale, and proposal immutability.
- [ ] Commit locally as `chore(acceptance): harden local verification and audit records`.

## Completion gate

Do not claim completion until the fresh verification output shows: all targeted and full MoonBit tests pass; all-target check/build passes; format and generated-interface checks pass; CLI smoke passes; the source script reports more than 8,000 non-blank tracked production lines; `git diff -- docs/competition/申报书.md` is empty; and `git status --short` shows only the intentionally preserved untracked proposal if no other user changes exist.
