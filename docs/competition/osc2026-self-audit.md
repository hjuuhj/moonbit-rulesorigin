# OSC2026-style self-audit

This checklist mirrors the dimensions requested by the competition material and the available OSC-style repository guidance.

- [x] Public repository metadata and stable project identifier.
- [x] MoonBit is the primary implementation language.
- [x] README explains purpose, scope, quick start, examples, package layout, license, and non-overlap.
- [x] Apache-2.0 license is present.
- [x] Runnable JSON example and JSON/JSONL CLI are present.
- [x] BOM, rules, evidence, version, and three-state result model are documented.
- [x] Tests cover graph boundaries, rule boundaries, missing facts, declaration conflicts, agreement version diffs, procurement sensitivity, audit reports, benchmark fixtures, codec, CLI, and all targets.
- [x] CI checks formatting, generated interfaces, build, check, and test on Linux, macOS, and Windows.
- [x] CI runs the tracked production source-scale gate with build artifacts and test files excluded.
- [x] The local source-scale gate reports 8,021 non-blank production MoonBit lines across 77 tracked production files; tests, `_build`, and `docs/competition/申报书.md` are excluded.
- [x] Fixed benchmark fixtures report real expected statuses and integer operation counts without claiming machine-independent wall-clock timings.
- [x] Commit history records design, domain, graph, rules, evaluator, codec, CLI, docs, and CI separately.
- [x] MoonCakes overlap keywords and adjacent-package conclusions are recorded.
- [x] Source and license provenance is recorded; no port claim is made.
- [ ] Publish the final package to MoonCakes after the public repository URL is stable. (Deferred: this acceptance pass is local-only; no registry publication was performed.)
- [ ] Verify both public remotes after publication and record their default branch and commit counts. (Deferred until the owner authorizes a push.)

Remote delivery and MoonCakes publication remain intentionally separate because this acceptance pass is local-only and the two release operations are independent.
