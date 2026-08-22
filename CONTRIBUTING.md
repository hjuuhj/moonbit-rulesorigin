# Contributing

Use the latest MoonBit toolchain and keep the project buildable on all supported targets.

Before opening a change:

```bash
moon fmt --check
moon check --target all --deny-warn
moon test --target all --deny-warn
moon info
./scripts/normalize_generated_interfaces.ps1
git diff --check
```

Keep domain rules deterministic and explain any rounding, version, or evidence decision in tests and documentation. Add a focused test before changing a rule boundary. Do not add credentials, private data, OCR samples, generated authors, or code without a traceable compatible license.

Keep public APIs package-local and documented. When a public interface changes, review the generated `pkg.generated.mbti` diff with `moon info` before committing. Use `scripts/verify_acceptance.ps1` for the complete cross-target verification sequence.
