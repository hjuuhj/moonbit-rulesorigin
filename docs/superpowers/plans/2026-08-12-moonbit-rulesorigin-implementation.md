# MoonBit RulesOrigin Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build `moonbit-rulesorigin` as a reusable typed MoonBit rules-of-origin engine with JSON/JSONL examples, CLI reporting, tests, CI, and hackathon-ready repository documentation.

**Architecture:** Keep public domain types in `core`, typed rule definitions in `rules`, graph validation and evaluation in `evaluate`, structured decoding/reporting in `codec`, and the executable boundary in `cmd/rulesorigin`. The first release is deterministic and offline: facts and rules are explicit inputs, and every result retains rule-level evidence and missing-information diagnostics.

**Tech Stack:** MoonBit latest stable toolchain, `moon.mod`/`moon.pkg`, `moonbitlang/core` JSON APIs only where verified locally, Apache-2.0, GitHub Actions, PowerShell acceptance scripts.

## Global Constraints

- First release is a typed library plus JSON/JSONL CLI; no OCR, network, database, or automatic external-law download.
- Support CTC/CTH/CTS, RVC build-up/build-down, complete acquisition, processing/minimal-processing, bilateral/regional accumulation, and cross-border processing.
- Return only `Qualified`, `NotQualified`, or `InsufficientInformation` for business evaluation; structural input/graph errors remain explicit errors.
- Use deterministic integer arithmetic for money and RVC thresholds; never use floating-point qualification comparisons.
- Keep only the authenticated repository owner as Git author; no virtual co-authors.
- Use Apache-2.0 and document original implementation and adjacent MoonCakes packages without copying them.
- CI and local checks must cover current MoonBit formatting, information generation, check, test, native test, build, and CLI acceptance.
- Preserve meaningful incremental history; the final remote repositories must each contain more than 10 valid commits.

---

### Task 1: Establish MoonBit module and baseline test harness

**Files:**
- Create: `moon.mod`
- Create: `moon.pkg`
- Create: `.gitignore`
- Create: `LICENSE`
- Create: `rulesorigin_test.mbt`
- Modify: `task_plan.md`, `progress.md`

**Interfaces:**
- Produces module metadata for package paths `hjuuhj/moonbit-rulesorigin`, `core`, `rules`, `evaluate`, `codec`, and `cmd/rulesorigin`.

- [ ] **Step 1: Inspect current toolchain and package syntax**

Run `moon version --all`, `moon fmt --help`, `moon info --help`, `moon check --help`, and `moon test --help`. Record exact support for `--deny-warn` in `findings.md` and use the installed syntax rather than guessing.

- [ ] **Step 2: Write the first failing public API test**

Create `rulesorigin_test.mbt` with a test that constructs `@core.Product`, `@core.MaterialNode`, and `@core.DecisionStatus::Qualified` through the public package API and inspects the status. The test should fail because the module and types do not yet exist.

- [ ] **Step 3: Run the red test**

Run `moon test`. Expected: compilation failure naming the missing `core` package/types, not a test typo.

- [ ] **Step 4: Add minimal module metadata and package stubs**

Create a modern `moon.mod` with module name `hjuuhj/moonbit-rulesorigin`, version `0.1.0`, Apache-2.0 license, README path, repository placeholder to be replaced with the final GitHub URL before publication, and preferred native target. Add root `moon.pkg` importing `core` for tests. Add package directories with `moon.pkg` files; initially only `core` needs source files.

- [ ] **Step 5: Add Apache-2.0 and ignore build output**

Add the complete Apache-2.0 text to `LICENSE`; ignore `_build/`, `.mooncakes/`, `.repos/`, `.moonagent/`, and local credential files.

- [ ] **Step 6: Commit the baseline scaffold**

Run `moon check`, then commit with `chore: initialize rules origin module`.

### Task 2: Implement core facts, validation values, and evidence types

**Files:**
- Create: `core/moon.pkg`
- Create: `core/status.mbt`
- Create: `core/facts.mbt`
- Create: `core/evidence.mbt`
- Create: `core/errors.mbt`
- Create: `core/core_test.mbt`
- Modify: `rulesorigin_test.mbt`

**Interfaces:**
- `@core.DecisionStatus`: `Qualified | NotQualified | InsufficientInformation`.
- `@core.OriginStatus`: `Originating | NonOriginating | Unknown`.
- `@core.EvidenceStatus`: `Verified | Declared | Missing | Conflicting`.
- `@core.Product`, `@core.MaterialNode`, `@core.ProcessStep`, `@core.SupplierDeclaration`, `@core.Evidence`, `@core.AgreementVersion`.
- `@core.new_product`, `@core.new_material`, `@core.new_evidence`, `@core.new_agreement`.
- `@core.money_units`, `@core.rvc_basis_points`, `@core.validate_identifier`.

- [ ] **Step 1: Add failing tests for value construction and validation**

Test that a product preserves code/value, RVC basis points compare exactly at the threshold, negative money is rejected, and missing evidence status is representable. Run `moon test core` and observe missing symbols.

- [ ] **Step 2: Implement status and error enums**

Define public enums with `Debug`, `Eq`, and `ToJson` derives where supported by the current toolchain. Define structured `InputError` cases for empty IDs, negative values, invalid codes, and invalid dates.

- [ ] **Step 3: Implement fact records and constructors**

Define records with stable string IDs and explicit references. Constructors validate IDs and non-negative numeric fields, returning typed errors. Keep records public and readable; do not expose mutable implementation maps.

- [ ] **Step 4: Implement evidence and agreement records**

Represent evidence source kind, provider, reference, status, and optional note. Represent agreement ID/version/effective date/member regions/accumulation mode as data, not global defaults.

- [ ] **Step 5: Run focused and full tests**

Run `moon test core`, `moon check`, and `moon fmt`. Expected: all core tests pass and no warnings are introduced.

- [ ] **Step 6: Commit the core domain model**

Commit with `feat(core): add origin facts and evidence model`.

### Task 3: Implement BOM graph construction and diagnostics

**Files:**
- Create: `evaluate/moon.pkg`
- Create: `evaluate/graph.mbt`
- Create: `evaluate/graph_errors.mbt`
- Create: `evaluate/graph_test.mbt`

**Interfaces:**
- `@evaluate.Bom`, `@evaluate.BomEdge`, `@evaluate.GraphError`.
- `@evaluate.Bom::new(root~ : String) -> Bom`.
- `@evaluate.Bom::add_product(product : @core.Product) -> Unit raise GraphError`.
- `@evaluate.Bom::add_material(material : @core.MaterialNode) -> Unit raise GraphError`.
- `@evaluate.Bom::add_edge(parent~ : String, child~ : String, quantity~ : Int, value_units~ : Int) -> Unit raise GraphError`.
- `@evaluate.Bom::validate(self : Bom) -> Array[String] raise GraphError`.
- `@evaluate.Bom::topological_order(self : Bom) -> Array[String] raise GraphError`.

- [ ] **Step 1: Write failing graph tests**

Cover a valid two-level BOM, missing child reference, duplicate node, self-cycle, multi-node cycle, negative edge value, and deterministic topological order. Run `moon test evaluate`; it must fail on missing graph API.

- [ ] **Step 2: Implement graph storage and edge validation**

Use package-local maps/arrays to store nodes and edges. Reject duplicate IDs, unknown parent/child IDs, invalid quantities, and negative values with typed `GraphError` cases.

- [ ] **Step 3: Implement cycle detection and topological order**

Use deterministic Kahn-style traversal over stable node order. Return a cycle error with a useful node witness when the result does not contain every node.

- [ ] **Step 4: Run graph tests and refactor only after green**

Run `moon test evaluate`, then `moon check` and `moon fmt`. Keep graph errors separate from business `InsufficientInformation`.

- [ ] **Step 5: Commit graph support**

Commit with `feat(evaluate): validate multi-level bom graphs`.

### Task 4: Implement typed rules and accumulation policies

**Files:**
- Create: `rules/moon.pkg`
- Create: `rules/tariff_shift.mbt`
- Create: `rules/rvc.mbt`
- Create: `rules/process_rules.mbt`
- Create: `rules/accumulation.mbt`
- Create: `rules/rules_test.mbt`

**Interfaces:**
- `@rules.TariffShiftKind`: `Ctc | Cth | Cts`.
- `@rules.RvcMethod`: `BuildDown | BuildUp`.
- `@rules.OriginRule`: `CompleteAcquisition | TariffShift(...) | RegionalValueContent(...) | Processing(...) | MinimalProcessing(...)`.
- `@rules.AccumulationMode`: `None | Bilateral | Regional | CrossBorderProcessing`.
- `@rules.TariffShiftRule::matches(input_code~ : String, output_code~ : String, exception~ : Bool) -> Bool raise @core.InputError`.
- `@rules.RvcRule::passes(originating_units~ : Int, total_units~ : Int, threshold_basis_points~ : Int) -> Bool raise @core.InputError`.
- `@rules.AccumulationPolicy::allows(region~ : String, supplier_region~ : String, mode~ : AccumulationMode) -> Bool`.

- [ ] **Step 1: Write failing rule tests**

Test CTC/CTH/CTS code-length boundaries, exception rejection, build-up/build-down RVC at exact threshold and one basis point below, zero denominator error, minimal-processing names, and accumulation membership. Run `moon test rules`; expected failure is missing rule symbols.

- [ ] **Step 2: Implement tariff-shift matching**

Validate non-empty numeric codes and compare prefixes at 2/4/6 digit boundaries. `Ctc` requires first 2 digits to change, `Cth` first 4, and `Cts` first 6; an explicit exception makes the rule fail.

- [ ] **Step 3: Implement exact integer RVC calculations**

Represent percentages in basis points. For build-down compute `(total - non_originating) * 10000 / total` using integer arithmetic; for build-up compute `originating * 10000 / total`. Reject zero/negative totals and compare using the rule’s inclusive threshold contract.

- [ ] **Step 4: Implement processing/minimal-processing and accumulation values**

Represent required process kinds, forbidden minimal operations, member regions, and explicit accumulation mode without calling external data sources.

- [ ] **Step 5: Run focused tests, check, and format**

Run `moon test rules`, `moon check`, and `moon fmt`; update only expected snapshots if needed.

- [ ] **Step 6: Commit typed rules**

Commit with `feat(rules): add tariff rvc and accumulation policies`.

### Task 5: Implement evaluator, tri-state decisions, and evidence aggregation

**Files:**
- Create: `evaluate/evaluator.mbt`
- Create: `evaluate/decision.mbt`
- Create: `evaluate/evidence_chain.mbt`
- Create: `evaluate/evaluator_test.mbt`

**Interfaces:**
- `@evaluate.RuleStatus`: `Passed | Failed | Missing`.
- `@evaluate.EvidenceRef`, `@evaluate.RuleEvaluation`, `@evaluate.Decision`.
- `@evaluate.Evaluator::evaluate(bom~ : @evaluate.Bom, agreement~ : @core.AgreementVersion, rules~ : Array[@rules.OriginRule]) -> @evaluate.Decision raise @evaluate.EvaluationError`.
- `@evaluate.Decision::status(self : Decision) -> @core.DecisionStatus`.
- `@evaluate.Decision::missing_fields(self : Decision) -> Array[String]`.
- `@evaluate.Decision::rule_evaluations(self : Decision) -> Array[@evaluate.RuleEvaluation]`.

- [ ] **Step 1: Write failing evaluator tests**

Add tests for: complete acquisition success, missing material origin returning insufficient information, failing tariff shift returning not qualified, exact RVC qualification, minimal processing rejection, bilateral accumulation accepted only for member regions, and evidence references attached to each rule result. Run `moon test evaluate` and observe missing evaluator APIs.

- [ ] **Step 2: Implement decision and rule-evaluation records**

Store status, agreement ID/version, rule ID, calculation summary, conclusion, missing fields, and evidence references. Keep rule results deterministic and inspectable.

- [ ] **Step 3: Implement bottom-up BOM evaluation**

Traverse the validated topological order, calculate originating/value contributions, apply explicit accumulation policy, and preserve source node IDs for each intermediate calculation.

- [ ] **Step 4: Implement rule combination semantics**

Require every configured rule to pass unless a rule reports missing information; missing takes precedence over a final positive result when necessary facts are absent, while an explicit failed rule produces `NotQualified` when facts are complete.

- [ ] **Step 5: Run evaluator tests and full test suite**

Run `moon test evaluate`, `moon test`, `moon check`, and `moon fmt`. Expected: all domain tests pass.

- [ ] **Step 6: Commit tri-state evaluator**

Commit with `feat(evaluate): produce explainable origin decisions`.

### Task 6: Implement JSON/JSONL codec and stable report rendering

**Files:**
- Create: `codec/moon.pkg`
- Create: `codec/input_model.mbt`
- Create: `codec/json_decode.mbt`
- Create: `codec/jsonl_decode.mbt`
- Create: `codec/report.mbt`
- Create: `codec/codec_test.mbt`

**Interfaces:**
- `@codec.InputDocument`, `@codec.InputRecord`, `@codec.ReportFormat`.
- `@codec.decode_json(input : String) -> @codec.InputDocument raise @codec.CodecError`.
- `@codec.decode_jsonl(input : String) -> @codec.InputDocument raise @codec.CodecError`.
- `@codec.render_json(decision~ : @evaluate.Decision) -> String`.
- `@codec.render_markdown(decision~ : @evaluate.Decision) -> String`.

- [ ] **Step 1: Discover exact local JSON APIs**

Run `moon ide doc "@json"`, `moon ide doc "@json.Json"`, and `moon ide doc "@json.parse"` after the module is initialized. Record exact signatures in `findings.md` before writing codec code.

- [ ] **Step 2: Write failing codec tests**

Test a valid JSON document, valid JSONL records, missing `schema_version`, unknown references, invalid numeric fields, line-numbered JSONL errors, and stable report fields. Run `moon test codec`; expected failure is missing codec APIs.

- [ ] **Step 3: Implement versioned input records and validation**

Decode into typed input records, validate schema version, IDs, references, numeric values, dates, and required top-level collections. Keep parsing errors separate from graph errors.

- [ ] **Step 4: Implement JSONL aggregation**

Parse one record per line, retain line numbers in errors, aggregate records in deterministic order, and reject duplicate IDs before evaluation.

- [ ] **Step 5: Implement JSON and Markdown rendering**

Render status, agreement/version/date, rule results, calculation inputs, evidence references, missing fields, and conclusions in stable field order. Do not include timestamps or environment-dependent values.

- [ ] **Step 6: Run codec tests and commit**

Run `moon test codec`, `moon check`, and `moon fmt`; commit with `feat(codec): add versioned json and report formats`.

### Task 7: Add executable CLI and boundary examples

**Files:**
- Create: `cmd/rulesorigin/moon.pkg`
- Create: `cmd/rulesorigin/main.mbt`
- Create: `cmd/rulesorigin/cli_test.mbt`
- Create: `examples/phone.json`
- Create: `examples/boundary-rvc.jsonl`
- Create: `examples/missing-origin.json`
- Create: `examples/cycle.json`
- Create: `README.mbt.md`
- Create: `README.md`

**Interfaces:**
- CLI flags: `--input`, `--format json|markdown`, `--agreement`, `--effective-date`.
- Exit codes: `0` for qualified, `10` for not qualified, `20` for insufficient information, `2` for input/graph/codec errors.

- [ ] **Step 1: Write failing CLI smoke test**

Add a test fixture assertion for `phone.json` containing `qualified`, a boundary RVC fixture containing an exact threshold result, and `missing-origin.json` containing `insufficient_information`. Run `moon test cmd/rulesorigin`; expected failure is missing executable package/API.

- [ ] **Step 2: Implement argument parsing and file loading**

Use verified current MoonBit native file/CLI APIs. Reject missing flag values and unsupported formats with exit code 2; do not silently select a default agreement or date.

- [ ] **Step 3: Wire codec, graph, rules, evaluator, and renderer**

Keep the CLI thin: decode input, construct rules from explicit agreement flags, evaluate, render, and map status/errors to documented exit codes.

- [ ] **Step 4: Add runnable examples and tested README snippets**

Document scope, MoonCakes overlap boundary, input schema, commands, output meanings, versioning, source/originality statement, license, and future extensions. Every command in README must correspond to a checked example or a documented environment prerequisite.

- [ ] **Step 5: Run examples and CLI tests**

Run `moon test cmd/rulesorigin`, `moon run cmd/rulesorigin -- --input examples/phone.json --format markdown --agreement RCEP --effective-date 2026-01-01`, and the JSONL boundary command. Record outputs in `progress.md`.

- [ ] **Step 6: Commit CLI and examples**

Commit with `feat(cmd): add structured rules origin cli examples`.

### Task 8: Add CI, acceptance scripts, source attribution, and project documents

**Files:**
- Create: `.github/workflows/check.yml`
- Create: `scripts/verify_acceptance.ps1`
- Create: `docs/competition/proposal.md`
- Create: `docs/domain/rules-of-origin.md`
- Create: `docs/source-attribution.md`
- Create: `CHANGELOG.md`
- Create: `CONTRIBUTING.md`
- Modify: `README.md`, `moon.mod`

- [ ] **Step 1: Add failing acceptance script checks**

Define checks for required files, zero unresolved placeholders, public package metadata, at least four examples, and a nonzero MoonBit source count. Run the script before adding files and verify it fails for the missing requirements.

- [ ] **Step 2: Implement local acceptance script**

Run format check, info generation, check, test, native test, build, CLI smoke cases, README/example presence, and print MoonBit source line/file counts. Use the current toolchain’s supported strict flags and fail on nonzero exit code.

- [ ] **Step 3: Add three-platform GitHub Actions workflow**

Follow `moonbit-community/.github/workflow-templates/check.yml`: checkout with `persist-credentials: false`, install latest MoonBit on Ubuntu/macOS/Windows, run `moon version --all`, `moon update`, all-target check/test, strict formatting/information checks where supported, CLI smoke cases, and `git diff --exit-code` after generated outputs.

- [ ] **Step 4: Add competition and source documentation**

Document the hackathon requirements, original implementation status, MoonCakes overlap search, no-port statement, license, AI-assisted development responsibility, source scale method, and explicit unsupported features.

- [ ] **Step 5: Run acceptance script and commit delivery infrastructure**

Run `powershell -ExecutionPolicy Bypass -File scripts/verify_acceptance.ps1`; fix all failures; commit with `ci: add cross-platform moonbit acceptance checks`.

### Task 9: Toolchain hardening, generated API review, and meaningful history

**Files:**
- Generated/modified: `pkg.generated.mbti` files from `moon info`
- Modify: any MoonBit files needed for strict warnings and formatting
- Modify: `progress.md`, `task_plan.md`

- [ ] **Step 1: Run the complete local verification matrix**

Run, in order: `moon fmt --deny-warn` (or the current strict equivalent recorded from help), `moon info --deny-warn` (or equivalent), `moon check --deny-warn`, `moon test --deny-warn`, `moon test --target native --deny-warn`, `moon build --target all`, and `powershell -ExecutionPolicy Bypass -File scripts/verify_acceptance.ps1`.

- [ ] **Step 2: Review public API generated interfaces**

Run `moon info`, inspect every `pkg.generated.mbti` diff, remove unintended public symbols, and keep intended domain/evaluator/codec APIs. Never edit generated interface files manually.

- [ ] **Step 3: Add final meaningful refinements and tests**

Use the verification findings to add missing boundary tests, diagnostics, or documentation. Each refinement must be behavior-bearing and committed separately; do not create empty or cosmetic commits solely to inflate history.

- [ ] **Step 4: Reach the required history with real milestones**

Ensure the local history contains at least these meaningful commits: design, scaffold, core, graph, rules, evaluator, codec, CLI, CI/docs, and verification hardening. Confirm `git log --format='%h %an <%ae> %s'` shows only the repository owner as author.

- [ ] **Step 5: Commit final verification**

Commit with `test: harden strict toolchain verification` only after fresh evidence shows all required checks pass.

### Task 10: Repository self-audit and publication preparation

**Files:**
- Create/modify: `docs/submission/self-audit.md`
- Modify: `moon.mod`, README repository links, CI if remote URL is known

- [ ] **Step 1: Write the self-audit checklist**

Check repository structure, README, LICENSE, source attribution, default branch, remote URLs, commit count, sole author, MoonBit file count/line count, examples, tests, CI, generated interfaces, MoonCakes metadata, and known scope limits.

- [ ] **Step 2: Verify GitHub CLI identity and repository availability**

Run `gh auth status` and ensure the active account is the authenticated owner. Do not use inactive cached accounts or raw token output. Check whether the intended GitHub repository exists before creating it.

- [ ] **Step 3: Verify GitLink publication inputs without persisting secrets**

Use the user-provided GitLink account only through an interactive/ephemeral credential path. Never place the password in a file, command history, commit, remote URL, or output. If GitLink creation cannot be completed safely through available tooling, stop and report the exact external-state blocker.

- [ ] **Step 4: Run self-audit and final local status**

Run the self-audit script, `git status --short`, `git branch --show-current`, `git remote -v`, `git log --oneline --count`, and author audit. Record any remaining publication-only steps in `progress.md`.

- [ ] **Step 5: Commit self-audit**

Commit with `docs: add hackathon submission self audit`.

## Plan Self-Review

- Spec coverage: architecture, domain model, rules, tri-state semantics, evidence chain, JSON/JSONL, CLI, tests, CI, source attribution, and repository audit each have an explicit task.
- Placeholder scan: no implementation step uses `TBD`, `TODO`, or an unspecified “handle later” instruction; current-toolchain probes are explicit steps because exact flags must be verified locally.
- Type consistency: package APIs are defined before consumers; `Decision`, `RuleEvaluation`, `InputDocument`, and CLI flags are named consistently across tasks.
- History: the plan creates more than 10 meaningful milestones when combined with the existing design commit.
