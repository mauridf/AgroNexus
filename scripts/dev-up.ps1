<#
.SYNOPSIS
    Sobe a infraestrutura local do AgroNexus e aguarda todos os serviços
    ficarem saudáveis.

.DESCRIPTION
    Wrapper para `docker compose up -d` que:
    1) Verifica se o arquivo .env existe (se não, orienta a copiar de .env.example).
    2) Executa `docker compose -f infra/compose.yml --env-file .env up -d`.
    3) Aguarda até 300s (configurável) para todos os serviços ficarem
       `healthy`, usando `scripts/dev-health.ps1`.

.PARAMETER TimeoutSeconds
    Tempo máximo de espera (padrão: 300s). ClamAV no primeiro up pode
    levar 2–5 min para baixar assinaturas.

.EXAMPLE
    .\scripts\dev-up.ps1
    .\scripts\dev-up.ps1 -TimeoutSeconds 600
#>
[CmdletBinding()]
param(
    [int]$TimeoutSeconds = 300
)

$ErrorActionPreference = 'Stop'
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
Set-Location $repoRoot

# 1) .env precisa existir
if (-not (Test-Path '.env')) {
    Write-Host "❌ Arquivo .env não encontrado em $repoRoot" -ForegroundColor Red
    Write-Host "   Copie o exemplo e rode de novo:" -ForegroundColor Yellow
    Write-Host "   Copy-Item .env.example .env" -ForegroundColor Yellow
    exit 1
}

# 2) Subir os serviços
Write-Host "🚀 Subindo infraestrutura (docker compose up -d)..." -ForegroundColor Cyan
docker compose -f infra/compose.yml --env-file .env up -d
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Falha no docker compose up." -ForegroundColor Red
    exit $LASTEXITCODE
}

# 3) Aguardar healthchecks
Write-Host "⏳ Aguardando serviços ficarem saudáveis (até ${TimeoutSeconds}s)..." -ForegroundColor Cyan
$deadline = (Get-Date).AddSeconds($TimeoutSeconds)
while ($true) {
    & "$PSScriptRoot\dev-health.ps1" -Quiet
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Todos os serviços saudáveis." -ForegroundColor Green
        exit 0
    }
    if ((Get-Date) -ge $deadline) {
        Write-Host "⚠️  Timeout: alguns serviços não ficaram saudáveis em ${TimeoutSeconds}s." -ForegroundColor Yellow
        & "$PSScriptRoot\dev-health.ps1"
        exit 1
    }
    Start-Sleep -Seconds 5
}