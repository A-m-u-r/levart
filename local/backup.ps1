$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$envFile = Join-Path $PSScriptRoot '.env'
if (-not (Test-Path -LiteralPath $envFile)) { throw 'Настройки базы не найдены. Сначала запустите Levart.' }
$compose = @('compose', '--env-file', $envFile, '-p', 'levart_portable', '-f', 'compose.yml')
function Check-LastExit { if ($LASTEXITCODE -ne 0) { throw "Docker command failed: $LASTEXITCODE" } }
$backupDir = Join-Path $PSScriptRoot ('backups/' + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'))
New-Item -ItemType Directory -Path $backupDir | Out-Null
docker @compose exec -T db pg_dump -U levart -d levart -Fc -f /tmp/levart-backup.dump
Check-LastExit
$dbContainer = docker @compose ps -q db
Check-LastExit
docker cp "${dbContainer}:/tmp/levart-backup.dump" (Join-Path $backupDir 'database.dump')
Check-LastExit
docker @compose exec -T db rm /tmp/levart-backup.dump
Check-LastExit
$apiContainer = docker @compose ps -q api
Check-LastExit
docker cp "${apiContainer}:/app/static/avatars" (Join-Path $backupDir 'avatars')
Check-LastExit
Copy-Item -LiteralPath $envFile -Destination (Join-Path $backupDir 'settings.env')
Write-Host "Резервная копия сохранена: $backupDir"
