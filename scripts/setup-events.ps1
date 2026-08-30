$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot

Write-Host "==> TurnWise Events — setup API + Web"
Write-Host ""

& (Join-Path $Root 'apps/api/scripts/setup.ps1')

Write-Host ""
Write-Host "==> Instalando dependencias do frontend..."
Push-Location (Join-Path $Root 'apps/web')
npm ci
Pop-Location

Write-Host ""
Write-Host "Pronto. Inicie em dois terminais:"
Write-Host "  cd apps/api; npm run start:dev"
Write-Host "  cd apps/web; npm start"
Write-Host ""
Write-Host "Abra http://localhost:4200"
