# Build release APK for testing on a physical Android phone.
# Usage: powershell -ExecutionPolicy Bypass -File scripts/build_apk_release.ps1

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)

$flutter = $env:FLUTTER_BIN
if (-not $flutter) {
    $candidates = @(
        'C:\Users\admin\Downloads\flutter_windows_3.44.1-stable\flutter\bin\flutter.bat',
        (Join-Path $env:LOCALAPPDATA 'flutter\bin\flutter.bat')
    )
    foreach ($c in $candidates) {
        if (Test-Path $c) { $flutter = $c; break }
    }
}
if (-not $flutter -or -not (Test-Path $flutter)) {
    Write-Error 'Flutter not found. Set FLUTTER_BIN or install Flutter.'
}

$apiUrl = $env:API_BASE_URL
if (-not $apiUrl) {
    $apiUrl = 'https://web-production-92a178.up.railway.app/api'
}

Write-Host "Building release APK -> API: $apiUrl" -ForegroundColor Cyan
Set-Location $root

& $flutter pub get
& $flutter build apk --release `
    --dart-define=API_BASE_URL=$apiUrl `
    --dart-define=PRODUCTION_API_URL=$apiUrl

$out = Join-Path $root 'build\app\outputs\flutter-apk\app-release.apk'
if (Test-Path $out) {
    Write-Host ''
    Write-Host 'SUCCESS — install on your phone:' -ForegroundColor Green
    Write-Host $out
    Write-Host ''
    Write-Host 'Demo login: client@joblink.test / Demo1234!'
} else {
    Write-Error 'Build finished but APK not found.'
}
