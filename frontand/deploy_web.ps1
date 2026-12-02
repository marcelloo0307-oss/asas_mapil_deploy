param(
  [Parameter(Mandatory=$true)]
  [string]$ApiUrl
)

$ErrorActionPreference = "Stop"
Write-Host "Building Flutter Web with API_URL=$ApiUrl ..." -ForegroundColor Cyan
flutter build web --release --dart-define=API_URL=$ApiUrl

Copy-Item -Path ".\vercel.json" -Destination ".\build\web\vercel.json" -Force
Write-Host "Build selesai di frontand\build\web! Siap deploy ke Vercel..." -ForegroundColor Green
Set-Location ".\build\web"
npx vercel --prod
