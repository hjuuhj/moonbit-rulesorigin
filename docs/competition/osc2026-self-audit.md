# OSC2026-style self-audit

This checklist mirrors the dimensions requested by the competition material and the available OSC-style repository guidance.

- [x] Public repository metadata and stable project identifier.
- [x] MoonBit is the primary implementation language.
- [x] README explains purpose, scope, quick start, examples, package layout, license, and non-overlap.
- [x] Apache-2.0 license is present.
- [x] Runnable JSON example and JSON/JSONL CLI are present.
- [x] BOM, rules, evidence, version, and three-state result model are documented.
- [x] Tests cover graph boundaries, rule boundaries, missing facts, codec, CLI, and all targets.
- [x] CI checks formatting, generated interfaces, build, check, and test on Linux, macOS, and Windows.
- [x] Commit history records design, domain, graph, rules, evaluator, codec, CLI, docs, and CI separately.
- [x] MoonCakes overlap keywords and adjacent-package conclusions are recorded.
- [x] Source and license provenance is recorded; no port claim is made.
- [ ] Publish the final package to MoonCakes after the public repository URL is stable.
- [ ] Verify both public remotes after publication and record their default branch and commit counts.

The last two items are release operations rather than source-tree properties and are intentionally checked again immediately before handoff.
