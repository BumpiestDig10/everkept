# Usage: powershell -ExecutionPolicy Bypass -File tool\check_permissions.ps1 -Phase <n>
param([int]$Phase = 0)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot\..
$apk = 'build\app\outputs\flutter-apk\app-release.apk'
# (owner Q-101) Never audit an APK left by an earlier build, and fail when the build or the reading fails.
if (Test-Path $apk) { Remove-Item $apk }
flutter build apk --release | Out-Host
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $apk)) {
  $code = $LASTEXITCODE; Pop-Location
  Write-Output "Permission audit FAILED: the release build failed (exit code $code)."; exit 1
}
$analyzer = Join-Path $env:ANDROID_HOME 'cmdline-tools\latest\bin\apkanalyzer.bat'
$perms = & $analyzer manifest permissions $apk
if ($LASTEXITCODE -ne 0 -or -not $perms) {
  $code = $LASTEXITCODE; Pop-Location
  Write-Output "Permission audit FAILED: apkanalyzer read no permissions (exit code $code)."; exit 1
}
$allowed = @('android.permission.USE_BIOMETRIC')
if ($Phase -ge 9) {
  $allowed += 'android.permission.POST_NOTIFICATIONS','android.permission.SCHEDULE_EXACT_ALARM',
              'android.permission.RECEIVE_BOOT_COMPLETED','android.permission.VIBRATE','android.permission.WAKE_LOCK'
}
# Flutter/AndroidX may add an app-private signature permission named <applicationId>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION: allow it.
$unexpected = $perms | Where-Object { $_ -and ($allowed -notcontains $_) -and ($_ -notlike 'com.everkept.app.*') }
Pop-Location
if ($unexpected) { Write-Error ("Unexpected permissions in release APK:`n" + ($unexpected -join "`n")); exit 1 }
Write-Output "Permission audit passed: $($perms -join ', ')"
