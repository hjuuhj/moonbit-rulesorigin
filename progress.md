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
