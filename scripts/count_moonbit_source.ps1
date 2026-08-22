param(
  [string]$Root = (Get-Location).Path
)

$tracked = git -C $Root ls-files -- '*.mbt'
$sourceFiles = @($tracked | Where-Object {
  $_ -notmatch '(^|[\\/])_build([\\/]|$)' -and
  $_ -notmatch '(^|[\\/])\.git([\\/]|$)' -and
  $_ -notmatch '(_test|_wbtest)\.mbt$'
})
$physical = 0
$nonBlank = 0
foreach ($relative in $sourceFiles) {
  $path = Join-Path $Root $relative
  $content = @(Get-Content -LiteralPath $path)
  $physical += $content.Count
  $nonBlank += @($content | Where-Object { $_.Trim().Length -gt 0 }).Count
}

[pscustomobject]@{
  tracked_production_files = $sourceFiles.Count
  tracked_production_physical_lines = $physical
  tracked_production_nonblank_lines = $nonBlank
  excluded_tests = '(_test|_wbtest).mbt'
  excluded_build = '_build'
  proposal_path = 'docs/competition/申报书.md (not counted and not modified)'
} | ConvertTo-Json

if ($nonBlank -le 8000) {
  throw "tracked production non-blank source is $nonBlank; acceptance target is greater than 8000"
}
