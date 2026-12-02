$ErrorActionPreference = "Stop"

Write-Host "Building Flutter Web..." -ForegroundColor Cyan
Set-Location "$PSScriptRoot\frontand"
flutter build web --release --no-pub

Set-Location $PSScriptRoot
if (Test-Path ".\public") {
  Remove-Item -Path ".\public" -Recurse -Force
}
New-Item -ItemType Directory -Path ".\public" | Out-Null
Copy-Item -Path ".\frontand\build\web\*" -Destination ".\public" -Recurse -Force

Write-Host "Selesai! Folder public\ siap di-deploy ke Vercel bersama /api." -ForegroundColor Green
