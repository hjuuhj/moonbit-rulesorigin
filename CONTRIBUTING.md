# Contributing

Use the latest MoonBit toolchain and keep the project buildable on all supported targets.

Before opening a change:

```bash
moon fmt
moon fmt --check
moon check --target all --deny-warn
moon test --target all --deny-warn
moon info
git diff --exit-code
```

Keep domain rules deterministic and explain any rounding, version, or evidence decision in tests and documentation. Add a focused test before changing a rule boundary. Do not add credentials, private data, OCR samples, generated authors, or code without a traceable compatible license.
