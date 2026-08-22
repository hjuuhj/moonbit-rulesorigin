# Progress Log

## 2026-08-12

- Read the applicable workflow, brainstorming, planning-with-files, MoonBit agent, and MoonBit orientation skill instructions.
- Confirmed the workspace is an empty Git repository with no commits or source files.
- Initialized persistent planning files.
- Collected the Feishu August hackathon requirements, MoonCakes overlap evidence, official MoonBit skills reference, and CI examples; details are in `findings.md`.
- User confirmed the first-release boundary: typed library plus JSON/JSONL CLI, no network/OCR/database.
- User approved the recommended typed-domain-model architecture, rule semantics, and data-flow/CLI/test design.
- Wrote and self-reviewed `docs/superpowers/specs/2026-08-12-moonbit-rulesorigin-design.md`.
- User approved the written design and instructed direct execution.
- Wrote `docs/superpowers/plans/2026-08-12-moonbit-rulesorigin-implementation.md`.
- Added the minimum MoonBit module/package scaffold without production types.
- The first RED run correctly reached the project layer; it failed because the new module was not yet present. Re-running now should isolate the missing public API failure.
- Core model GREEN: `moon check --deny-warn`, `moon test --deny-warn` (3/3), `moon info`, and formatting completed successfully.
- Committed `dfd4c59 chore: initialize rules origin module` and `39857ac feat(core): add origin facts and evidence model`.
- Started BOM graph RED tests for valid topology, missing references, and cycles.
- Implemented `Bom`, `BomEdge`, and typed graph diagnostics; next verification is `moon fmt` plus `moon test evaluate --deny-warn`.
- `moon ide doc` confirmed current replacements: `Map::default`, `Array::rev`, and `!expr`; applying these instead of deprecated APIs.
- BOM graph GREEN: `moon test evaluate --deny-warn` passed 3/3; committed `f064a37 feat(evaluate): validate multi-level bom graphs`.
- Started typed rules RED tests for tariff shifts, exact integer RVC, and member-region accumulation.
- Rules GREEN: tariff-shift, RVC, and accumulation tests pass under `moon test rules --deny-warn`; committed `ecc0039 feat(rules): add tariff rvc and accumulation policies`.
- Evaluator RED isolated current labelled-argument and package-import diagnostics; corrected the fixtures and implemented tri-state decisions, rule evaluations, and material evidence references.
- Evaluator GREEN: `moon check evaluate --deny-warn` and `moon test evaluate --deny-warn` pass (6/6).
- Queried the current JSON and environment APIs from the installed MoonBit toolchain before implementing the codec boundary.
- Codec debugging found an empty-product fixture causing the intended input guard to fire; corrected the fixture and verified codec tests on native, wasm-gc, and JS targets (2/2 on each).
- Added the JSON/JSONL CLI, native executable entry, example document, competition proposal, domain semantics, source attribution, self-audit, contribution guide, changelog, and cross-platform CI.
- Acceptance debugging found Windows command-line quoting strips JSON object quotes; added a deterministic `--demo` executable smoke path while retaining JSON/JSONL codec and CLI tests for structured input.
- Current full verification reaches 18/18 tests on wasm, wasm-gc, JS, and native, with all-target check/build, `moon fmt --check`, generated-interface diff, and acceptance smoke test passing.
- RVC review found Build-down and Build-up had shared one input path; added optional explicit non-originating value support and a 4-case rules boundary test.
- Added evidence provenance and invalid-input boundary tests; the full matrix now passes 21/21 on wasm, wasm-gc, JS, and native.
- Documented the CLI contract, exit codes, output shape, and shell portability boundary.
- Created and verified the public GitHub repository under the authorized `hjuuhj` account.
- Created the public GitLink repository under the authorized `hjuuhj` account; the platform-created seed commit was replaced with the complete local history through verified SSH push.
- Verified both hosted repositories contain the same owner-authored history; GitHub uses `main` and GitLink uses its platform default `master` branch.

## 2026-08-22 local continuation

- Restored the existing plan after an interrupted turn. Preserved the untracked proposal as read-only.
- Recomputed tracked production scale without `_build`, generated artifacts, or tests: 1,580 physical lines / 1,491 non-blank lines across 17 `.mbt` files.
- Confirmed local MoonBit toolchain is `0.1.20260814`; current CI already has a three-OS matrix but still needs local command verification and any targeted hardening.
- Reviewed the accessible public `osc2026-guide` references and community workflow template. Firecrawl was unavailable, so no Firecrawl result is claimed.
- Design gate pending for the next implementation phase: expand declaration lifecycle/conflict diagnostics, agreement/version comparison, certificate/audit output, and procurement sensitivity analysis with real tests and benchmark fixtures; target a measured tracked production scale above 8,000 lines, with no proposal edits and no push/publish.
- `assurance` TDD cycle completed: 2/2 tests pass for declaration validity, evidence coverage, conflicts, duplicate IDs, and invalid periods.
- `agreements` TDD cycle completed: 2/2 tests pass for effective versions, duplicate versions, rule changes, added rules, and member-region diffs.
- `planning` TDD cycle completed: 2/2 tests pass for qualifying substitutions, RVC recomputation, region constraints, negative totals, and deterministic ranking.
- `audit` TDD cycle completed: 2/2 tests pass for decision-to-audit conversion, evidence retention, missing actions, status counts, and stable rendering.
- `benchmarks` TDD cycle completed: 2/2 tests pass for fixed fixtures, operation-count checks, expected status counts, and caller-supplied timing labeling.
- Workspace-only source estimate after expansion is 20,263 physical / 18,885 non-blank production lines before tracked-file commit; the final acceptance count must come from `scripts/count_moonbit_source.ps1` after these files are tracked.

## 2026-08-22 final local acceptance

- User confirmed the approved expansion direction. Added declaration risk registers, agreement release plans and catalog snapshots, scenario ranking, audit projections/statistics, benchmark replay/reporting, and boundary tests.
- Final tracked production count: 77 `.mbt` files, 8,580 physical lines, 8,021 non-blank lines; tests, `_build`, and `docs/competition/申报书.md` excluded by `scripts/count_moonbit_source.ps1`.
- Final verification passed: MoonBit check all targets; 45/45 tests on wasm, wasm-gc, JS, and native; native CLI build; `moon fmt --check`; `moon info`; generated-interface normalization with clean diff; `scripts/verify_acceptance.ps1`.
- Added and corrected generated `pkg.generated.mbti` interfaces in commit `93c88a2` so the CI interface-drift gate is clean.
- README was kept as a mature public-project document and contains no internal proposal/contributor/acceptance wording. Apache-2.0 remains present.
- No GitHub/GitLink push and no Mooncakes publication were performed. The only untracked file is the unchanged proposal.
