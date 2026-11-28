# Generar_Issues_Sprint_1.ps1
# -------------------------------------------------------------------------
# Acceso directo para ejecutar la generación de Issues del Sprint 1 en SabiApp
# -------------------------------------------------------------------------

param(
    [string]$Token
)

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$TargetScript = Join-Path $ScriptDir "01_Repositorio\05_Generador_Masivo_Issues.ps1"

if (Test-Path $TargetScript) {
    if ($Token) {
        & $TargetScript -Token $Token
    } else {
        & $TargetScript
    }
} else {
    Write-Host "[ERROR] No se encuentra $TargetScript" -ForegroundColor Red
}
