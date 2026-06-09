# Build JobLink release AAB for Google Play Store.
# Usage (from joblink folder):
#   powershell -ExecutionPolicy Bypass -File scripts/build_playstore.ps1
#
# First-time: create android/key.properties (see android/key.properties.example)
# and upload-keystore.jks in the android/ folder.

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$androidDir = Join-Path $root 'android'
$keyProps = Join-Path $androidDir 'key.properties'
$keystore = Join-Path $androidDir 'upload-keystore.jks'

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

if (-not (Test-Path $keyProps)) {
    Write-Host ''
    Write-Host '=== Google Play requires a release signing key ===' -ForegroundColor Yellow
    Write-Host '1. cd android'
    Write-Host '2. keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload'
    Write-Host '3. Copy key.properties.example to key.properties and fill passwords'
    Write-Host ''
    Write-Host 'Building with DEBUG signing (for testing only — not for Play upload)...' -ForegroundColor Yellow
} elseif (-not (Test-Path $keystore)) {
    Write-Error "key.properties exists but upload-keystore.jks not found at $keystore"
}

Write-Host "Building app bundle -> API: $apiUrl" -ForegroundColor Cyan
Set-Location $root

& $flutter pub get
$build = & $flutter build appbundle --release `
    --dart-define=API_BASE_URL=$apiUrl `
    --dart-define=PRODUCTION_API_URL=$apiUrl 2>&1
$build | Write-Host
if ($LASTEXITCODE -ne 0) {
    Write-Error 'Flutter build failed. Fix errors above and try again.'
}

$out = Join-Path $root 'build\app\outputs\bundle\release\app-release.aab'
if (Test-Path $out) {
    Write-Host ''
    Write-Host 'SUCCESS — upload this file to Google Play Console:' -ForegroundColor Green
    Write-Host $out
    Write-Host ''
    Write-Host 'Play Console: https://play.google.com/console'
} else {
    Write-Error 'Build finished but AAB not found.'
}
