# satBOT · iniciar servidor en Windows 11 (PowerShell)
# Equivalente a deploy/iniciar.sh
param([switch]$SinVoz)

$ErrorActionPreference = "Stop"
$Raiz = (Get-Item $PSScriptRoot).Parent.FullName
Set-Location $Raiz

$Conf = ".env"; if (-not (Test-Path $Conf)) { $Conf = ".env.ejemplo" }
Write-Host "Cargando configuración de $Conf ..." -ForegroundColor Cyan
if (Test-Path $Conf) {
    Get-Content $Conf | Where-Object { $_ -match "^\s*[A-Za-z_][A-Za-z0-9_]*\s*=" -and $_ -notmatch "^\s*#" } | ForEach-Object {
        $line = $_.Trim()
        $clave, $valor = $line -split "=", 2
        $env:$clave = $valor.Trim().Trim('"')
    }
}

if (-not $env:SATBOT_REGISTROS) { $env:SATBOT_REGISTROS = "datos" }
if ($env:SATBOT_REGISTROS -notmatch "^[a-zA-Z]:\\|^\\\\") { $env:SATBOT_REGISTROS = Join-Path $Raiz $env:SATBOT_REGISTROS }

if (-not $env:SATBOT_BANCO) { $env:SATBOT_BANCO = "evaluacion\banco_depurado.json" }
if ($env:SATBOT_BANCO -notmatch "^[a-zA-Z]:\\|^\\\\") { $env:SATBOT_BANCO = Join-Path $Raiz $env:SATBOT_BANCO }

$env:HF_HUB_OFFLINE = "1"
if (-not $env:SATBOT_CLAVE_DUDAS) { $env:SATBOT_CLAVE_DUDAS = "" }

$host = if ($env:SATBOT_HOST) { $env:SATBOT_HOST } else { "127.0.0.1" }
$puerto = if ($env:SATBOT_PUERTO) { $env:SATBOT_PUERTO } else { "8840" }

Write-Host "Levantando satBOT en http://$host:$puerto/" -ForegroundColor Green
& .venv\Scripts\uvicorn.exe servidor:app --app-dir "$Raiz\app" --host $host --port $puerto
