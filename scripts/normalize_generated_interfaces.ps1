$ErrorActionPreference = "Stop"

$files = Get-ChildItem -Path . -Filter "pkg.generated.mbti" -File -Recurse |
  Where-Object { $_.FullName -notlike "*\_build\*" -and $_.FullName -notlike "*\.mooncakes\*" }

foreach ($file in $files) {
  $text = [IO.File]::ReadAllText($file.FullName)
  $normalized = $text.TrimEnd([char]13, [char]10) + "`n"
  [IO.File]::WriteAllText($file.FullName, $normalized, [Text.UTF8Encoding]::new($false))
}
