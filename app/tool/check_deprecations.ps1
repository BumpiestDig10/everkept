# DEP-03: fails if any direct or dev dependency is discontinued.
# Usage: powershell -ExecutionPolicy Bypass -File tool\check_deprecations.ps1
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot\..
$raw = flutter pub outdated --json | Out-String
Pop-Location
$start = $raw.IndexOf('{')
if ($start -lt 0) { Write-Error 'flutter pub outdated --json returned no JSON.'; exit 1 }
$data = $raw.Substring($start) | ConvertFrom-Json
$packages = @($data.packages)
# If the JSON has no isDiscontinued field, the check cannot work: stop and ask (DEP-03).
foreach ($p in $packages) {
  if (-not ($p.PSObject.Properties.Name -contains 'isDiscontinued')) {
    Write-Error "The JSON of 'flutter pub outdated' has no isDiscontinued field (package $($p.package)). Stop and ask the owner (DEP-03)."
    exit 1
  }
}
$bad = $packages | Where-Object { $_.kind -ne 'transitive' -and $_.isDiscontinued -eq $true }
if ($bad) {
  Write-Error ("Discontinued packages:`n" + (($bad | ForEach-Object { "$($_.package) (replaced by: $($_.replacedBy))" }) -join "`n"))
  exit 1
}
Write-Output "Deprecation check passed: no direct or dev dependency is discontinued ($($packages.Count) packages listed by pub outdated)."
