# C-11: every .dart file under app\lib\ has fewer than 400 lines (owner, Q-74).
# Usage: powershell -ExecutionPolicy Bypass -File tool\check_file_lengths.ps1
$ErrorActionPreference = 'Stop'
$limit = 400
# P10-T1c split the three files that were over the limit; no exceptions are left.
$exceptions = @()

$app = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$failed = @()
$checked = 0
foreach ($file in Get-ChildItem -Path (Join-Path $app 'lib') -Recurse -File -Filter '*.dart') {
  $path = $file.FullName.Substring($app.Length + 1).Replace('\', '/')
  # Generated files are not checked.
  if ($path -like '*.g.dart') { continue }
  if ($file.Name -eq 'app_database.steps.dart') { continue }
  if ($path -like 'lib/l10n/app_localizations*.dart') { continue }
  if ($exceptions -contains $path) { continue }
  $checked++
  $lines = [System.IO.File]::ReadAllLines($file.FullName).Length
  if ($lines -ge $limit) { $failed += "$path ($lines lines)" }
}

if ($failed.Count -gt 0) {
  Write-Output "Files with $limit lines or more (C-11):"
  $failed | ForEach-Object { Write-Output "  $_" }
  exit 1
}
Write-Output "File length check passed: $checked files under lib/ have fewer than $limit lines."
exit 0
