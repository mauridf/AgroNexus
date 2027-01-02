<#
.SYNOPSIS
    Verifica a saúde dos serviços da infraestrutura local.

.DESCRIPTION
    Consulta `docker compose ps` e imprime uma tabela com:
    NOME | STATUS | HEALTH (healthy/unhealthy/starting).
    Retorna exit 0 se TODOS os serviços esperados estiverem `healthy`;
    1 caso contrário.

    Serviços esperados: postgres, redis, rabbitmq, minio, clamav, otel-collector.

.PARAMETER Quiet
    Suprime a tabela — apenas retorna o exit code (útil em loops).
#>
[CmdletBinding()]
param(
    [switch]$Quiet
)

$ErrorActionPreference = 'Stop'
Set-Location (Resolve-Path (Join-Path $PSScriptRoot '..'))

$expected = @('postgres', 'redis', 'rabbitmq', 'minio', 'clamav', 'otel-collector')

# Coleta JSON por serviço (um por linha quando usando --format json)
$raw = & docker compose -f infra/compose.yml ps --format json 2>$null
if ($LASTEXITCODE -ne 0 -or -not $raw) {
    if (-not $Quiet) {
        Write-Host "❌ Nenhum container do compose encontrado (rode .\scripts\dev-up.ps1)." -ForegroundColor Red
    }
    exit 1
}

# `docker compose ps --format json` devolve um JSON por linha (não um array)
$services = $raw -split "`n" | Where-Object { $_.Trim() } | ForEach-Object { $_ | ConvertFrom-Json }

$results = @()
foreach ($svc in $expected) {
    $entry = $services | Where-Object { $_.Service -eq $svc } | Select-Object -First 1
    if (-not $entry) {
        $results += [pscustomobject]@{ Service = $svc; Status = 'missing'; Health = 'missing' }
    } else {
        $health = if ($entry.Health) { $entry.Health } else { '-' }
        $results += [pscustomobject]@{
            Service = $svc
            Status  = $entry.State
            Health  = $health
        }
    }
}

if (-not $Quiet) {
    $results | Format-Table -AutoSize
}

$allHealthy = ($results | Where-Object { $_.Health -ne 'healthy' }).Count -eq 0
if ($allHealthy) {
    if (-not $Quiet) { Write-Host "✅ Todos os serviços saudáveis." -ForegroundColor Green }
    exit 0
} else {
    if (-not $Quiet) { Write-Host "⚠️  Há serviços não saudáveis (ou missing)." -ForegroundColor Yellow }
    exit 1
}