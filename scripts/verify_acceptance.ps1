$ErrorActionPreference = "Stop"

if (-not (Test-Path "examples/basic.json")) {
  throw "examples/basic.json is missing"
}

& "$PSScriptRoot/count_moonbit_source.ps1"

$output = moon run cmd/rulesorigin -- --demo
if ($LASTEXITCODE -ne 0) {
  throw "CLI exited with $LASTEXITCODE"
}
if ($output -notmatch '"status"\s*:\s*"Qualified"') {
  throw "CLI output did not contain a Qualified decision: $output"
}

$benchmark = moon run cmd/rulesorigin -- --benchmark
if ($LASTEXITCODE -ne 0) {
  throw "benchmark CLI exited with $LASTEXITCODE"
}
if ($benchmark -notmatch 'operations=20' -or $benchmark -notmatch 'evaluate\.Evaluator') {
  throw "benchmark CLI did not report evaluator-backed counters: $benchmark"
}

moon fmt --check
moon check --target all --deny-warn
moon test --target all --deny-warn
moon info
& "$PSScriptRoot/normalize_generated_interfaces.ps1"
git diff --exit-code -- '*.mbt' '*.mbti'
if ($LASTEXITCODE -ne 0) {
  throw "MoonBit source or generated interface files changed during acceptance verification"
}

Write-Output "RulesOrigin acceptance checks passed."
