# satBOT · instalación en Windows 11 (PowerShell)
# Equivalente a deploy/instalar.sh
# Uso: .\deploy\instalar.ps1 [-Prefijo /satbot] [-SinDatos] [-SinVoz] [-Pdf]
param(
    [string]$Prefijo = "/satbot",
    [switch]$SinDatos,
    [switch]$SinVoz,
    [switch]$Pdf
)

$ErrorActionPreference = "Stop"
$Raiz = (Get-Item $PSScriptRoot).Parent.FullName
Set-Location $Raiz

# Verificar Python 3.12+
$python = Get-Command python -ErrorAction SilentlyContinue
if (-not $python) { $python = Get-Command python3 -ErrorAction SilentlyContinue }
if (-not $python) { throw "No se encontró python. Instala Python 3.12 o más nuevo desde https://python.org" }
$version = $python.FileVersionInfo.ProductVersion
$versionNum = [version]::new($version.Split('.')[0..1] -join '.')
if ($versionNum -lt [version]"3.12") { throw "Se requiere Python 3.12 o más nuevo (tienes $version)" }

Write-Host "· Entorno de Python en .venv" -ForegroundColor Cyan
if (-not (Test-Path ".venv")) { & python -m venv .venv }
& .venv\Scripts\python.exe -m pip install --upgrade pip -q
& .venv\Scripts\python.exe -m pip install -r requirements.txt -q

Write-Host "· Configuración" -ForegroundColor Cyan
if (-not (Test-Path ".env")) { Copy-Item .env.ejemplo .env; Write-Host "  .env creado a partir de .env.ejemplo" }
# Cargar variables de .env (simple)
if (Test-Path ".env") {
    Get-Content .env | Where-Object { $_ -match "^\s*[A-Za-z_][A-Za-z0-9_]*\s*=" -and $_ -notmatch "^\s*#" } | ForEach-Object {
        $line = $_.Trim()
        $clave, $valor = $line -split "=", 2
        $env:$clave = $valor.Trim().Trim('"')
    }
}
if (-not $env:HF_HOME) { $env:HF_HOME = "" }

Write-Host "· Modelos locales" -ForegroundColor Cyan
$vozArg = if ($SinVoz) { "--sin-voz" } else { "" }
& .venv\Scripts\python.exe herramientas\bajar_modelos.py $vozArg

if (-not $SinDatos) {
    Write-Host "· Datos públicos de la SAT" -ForegroundColor Cyan
    $pdfArg = if ($Pdf) { "--pdf" } else { "" }
    & .venv\Scripts\python.exe herramientas\rehacer_datos.ps1 $pdfArg
}

Write-Host "Instalado.`nPara probar:  .\deploy\iniciar.ps1   → http://127.0.0.1:8840/" -ForegroundColor Green
Write-Host "Nota: en Windows no hay systemd ni nginx. Levanta el servidor con iniciar.ps1 y úsalo directamente." -ForegroundColor Yellow
