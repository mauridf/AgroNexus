<#
.SYNOPSIS
    Reseta a infraestrutura local: derruba, apaga volumes e sobe de novo.

.DESCRIPTION
    `docker compose down -v` + `up -d` + aguarda healthchecks.
    PERDE TODOS OS DADOS locais (banco, arquivos no MinIO, filas do Rabbit).
    Pede confirmação antes de destruir.

.PARAMETER Force
    Pula a confirmação interativa (útil em CI ou scripts de bootstrap).
#>
[CmdletBinding()]
param(
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
Set-Location (Resolve-Path (Join-Path $PSScriptRoot '..'))

if (-not $Force) {
    $answer = Read-Host "⚠️  Isso APAGA os dados locais (volumes). Continuar? (s/N)"
    if ($answer -notmatch '^[sS]$') {
        Write-Host "Cancelado." -ForegroundColor Yellow
        exit 0
    }
}

Write-Host "🧹 Derrubando e removendo volumes..." -ForegroundColor Cyan
if (Test-Path '.env') {
    docker compose -f infra/compose.yml --env-file .env down -v
} else {
    docker compose -f infra/compose.yml down -v
}
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "🚀 Subindo de novo..." -ForegroundColor Cyan
& "$PSScriptRoot\dev-up.ps1"
exit $LASTEXITCODE