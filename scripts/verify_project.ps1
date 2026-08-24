$ErrorActionPreference = "Stop"

function Get-InterfaceSnapshot {
  @(Get-ChildItem -Path . -Filter "pkg.generated.mbti" -File -Recurse |
      Where-Object { $_.FullName -notlike "*\_build\*" -and $_.FullName -notlike "*\.mooncakes\*" } |
      Sort-Object FullName |
      ForEach-Object {
        "{0}|{1}" -f $_.FullName, (Get-FileHash -Algorithm SHA256 -LiteralPath $_.FullName).Hash
      })
}

if (-not (Test-Path "examples/basic.json")) {
  throw "examples/basic.json is missing"
}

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
moon build cmd/rulesorigin --target native
$interfacesBefore = Get-InterfaceSnapshot
moon info
& "$PSScriptRoot/normalize_generated_interfaces.ps1"
$interfacesAfter = Get-InterfaceSnapshot
$interfaceDrift = Compare-Object -ReferenceObject $interfacesBefore -DifferenceObject $interfacesAfter
if ($null -ne $interfaceDrift) {
  throw "Generated interface files changed during project verification"
}

Write-Output "RulesOrigin project checks passed."
