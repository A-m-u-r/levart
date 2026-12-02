$ErrorActionPreference = 'Stop'
try {
    & (Join-Path $PSScriptRoot 'start-backend.ps1')
    & (Join-Path $PSScriptRoot 'start-android.ps1')
} catch {
    Write-Host ("Ошибка: " + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
