# Build release APK pointing at Railway production API
param(
    [Parameter(Mandatory = $true)]
    [string]$ApiUrl
)

Set-Location $PSScriptRoot\..\joblink
flutter pub get
flutter build apk --release --dart-define=API_BASE_URL=$ApiUrl
Write-Host ""
Write-Host "APK: build\app\outputs\flutter-apk\app-release.apk"
Write-Host "API: $ApiUrl"

