# satBOT · rehacer datos en Windows 11 (PowerShell)
# Equivalente a herramientas/rehacer_datos.sh
# Uso: .\herramientas\rehacer_datos.ps1 [-Pdf]
param([switch]$Pdf)

$ErrorActionPreference = "Stop"
$Raiz = (Get-Item $PSScriptRoot).Parent.FullName
Set-Location $Raiz

$Py = "$Raiz\.venv\Scripts\python.exe"
if (-not (Test-Path $Py)) { throw "No se encontró .venv\Scripts\python.exe. Ejecuta primero deploy\instalar.ps1" }

if (Test-Path ".env") {
    Get-Content .env | Where-Object { $_ -match "^\s*[A-Za-z_][A-Za-z0-9_]*\s*=" -and $_ -notmatch "^\s*#" } | ForEach-Object {
        $line = $_.Trim()
        $clave, $valor = $line -split "=", 2
        $env:$clave = $valor.Trim().Trim('"')
    }
}
if (-not $env:HF_HOME) { $env:HF_HOME = "" }

Write-Host "1/5 corpus de páginas → corpus\crudo/" -ForegroundColor Cyan
& $Py herramientas\bajar_corpus.py

Write-Host "2/5 fragmentos → corpus\fragmentos.jsonl" -ForegroundColor Cyan
& $Py herramientas\construir_corpus.py

Write-Host "3/5 todo lo público → datos\publico\crudo\" -ForegroundColor Cyan
& $Py herramientas\bajar_publico.py

Write-Host "4/5 base → datos\sat_publico.sqlite" -ForegroundColor Cyan
& $Py herramientas\base_publica.py

if ($Pdf) {
    Write-Host "    PDF enlazados → datos\publico\pdf*" -ForegroundColor Cyan
    & $Py herramientas\bajar_pdfs.py
    Write-Host "    base con PDF" -ForegroundColor Cyan
    & $Py herramientas\base_publica.py
}

$env:HF_HUB_OFFLINE = "1"
Write-Host "5/5 vectores del buscador → datos\vectores_*" -ForegroundColor Cyan
& $Py herramientas\calcular_vectores.py

Write-Host "Listo." -ForegroundColor Green
