<#
.SYNOPSIS
    Derruba a infraestrutura local (mantém volumes).

.DESCRIPTION
    Wrapper para `docker compose down` — mantém os volumes nomeados
    (pgdata, miniodata, etc.), então os dados persistem entre execuções.
    Para apagar volumes, use `dev-reset.ps1`.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Set-Location (Resolve-Path (Join-Path $PSScriptRoot '..'))

if (-not (Test-Path '.env')) {
    Write-Host "⚠️  .env não encontrado — usando defaults do compose." -ForegroundColor Yellow
    docker compose -f infra/compose.yml down
} else {
    docker compose -f infra/compose.yml --env-file .env down
}

exit $LASTEXITCODE