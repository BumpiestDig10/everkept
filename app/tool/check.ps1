# Usage: powershell -ExecutionPolicy Bypass -File tool\check.ps1 -Phase <n>
# Runs the format check, analyzer (deprecations are errors, DEP-01), tests,
# the discontinued-package check (DEP-03) and the release permission audit.
param([int]$Phase = 0)
$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
Push-Location $root
$failed = @()

function Invoke-Step([string]$name, [scriptblock]$body) {
  Write-Output "=== $name ==="
  & $body
  if ($LASTEXITCODE -ne 0) {
    $script:failed += $name
    Write-Output "FAILED: $name"
  }
}

try {
  Invoke-Step 'dart format' { dart format --output=none --set-exit-if-changed . }
  Invoke-Step 'check_file_lengths' { powershell -ExecutionPolicy Bypass -File "$PSScriptRoot\check_file_lengths.ps1" }
  Invoke-Step 'flutter analyze' { flutter analyze }
  Invoke-Step 'flutter test' { flutter test }
  Invoke-Step 'check_deprecations' { powershell -ExecutionPolicy Bypass -File "$PSScriptRoot\check_deprecations.ps1" }
  Invoke-Step 'check_permissions' { powershell -ExecutionPolicy Bypass -File "$PSScriptRoot\check_permissions.ps1" -Phase $Phase }
}
finally {
  Pop-Location
}

if ($failed.Count -gt 0) {
  Write-Output ("CHECK FAILED: " + ($failed -join ', '))
  exit 1
}
Write-Output "CHECK PASSED (phase $Phase)"
exit 0
