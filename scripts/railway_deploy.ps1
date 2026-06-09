# Deploy JobLink backend to Railway
# Prerequisites: railway CLI (npm i -g @railway/cli) and railway login

$BackendRoot = Join-Path $PSScriptRoot "..\joblink-backend"
Set-Location $BackendRoot

Write-Host "=== JobLink Railway deploy ===" -ForegroundColor Cyan
Write-Host "Backend: $BackendRoot"

if (-not (Get-Command railway -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "Install Railway CLI:" -ForegroundColor Yellow
    Write-Host "  npm install -g @railway/cli"
    Write-Host "  railway login"
    Write-Host ""
    Write-Host "Then in Railway dashboard:" -ForegroundColor Yellow
    Write-Host "  1. New Project -> Deploy from GitHub (or railway init)"
    Write-Host "  2. Root directory: joblink-backend"
    Write-Host "  3. Add PostgreSQL plugin -> DATABASE_URL auto-linked"
    Write-Host "  4. Set variables (see .env.example Railway section)"
    Write-Host "  5. Generate domain -> copy URL"
    Write-Host ""
    Write-Host "Flutter production API:"
    Write-Host "  flutter run --dart-define=API_BASE_URL=https://YOUR-APP.up.railway.app/api"
    exit 0
}

Write-Host "Running deploy checklist..."
.\venv\Scripts\python.exe manage.py check_deploy

Write-Host ""
Write-Host "Deploying with Railway CLI..."
railway up

Write-Host ""
Write-Host "After deploy:" -ForegroundColor Green
Write-Host "  railway run python manage.py seed_demo"
Write-Host "  railway run python manage.py create_admin"
Write-Host "  curl https://YOUR-APP.up.railway.app/api/health/"
