$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$project = if ($env:LEVART_PROJECT) { $env:LEVART_PROJECT } else { 'levart_portable' }
$envFile = Join-Path $PSScriptRoot '.env'
function Check-LastExit { if ($LASTEXITCODE -ne 0) { throw "Docker command failed: $LASTEXITCODE" } }
function New-Secret {
    $bytes = New-Object byte[] 32
    $generator = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $generator.GetBytes($bytes) } finally { $generator.Dispose() }
    return -join ($bytes | ForEach-Object { $_.ToString('x2') })
}
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw 'Docker не найден. Установите и запустите Docker Desktop, затем повторите.'
}
docker info *> $null
if ($LASTEXITCODE -ne 0) { throw 'Docker Desktop не запущен. Запустите его и дождитесь полной загрузки.' }
if (-not (Test-Path -LiteralPath $envFile)) {
    $volumes = @(docker volume ls --format '{{.Name}}')
    Check-LastExit
    if ($volumes -contains "${project}_levart_db") {
        throw 'Найдена существующая база без файла local\.env. Запуск остановлен, чтобы не потерять доступ к данным. Восстановите файл из резервной копии.'
    }
    $values = @("LEVART_DB_PASSWORD=$(New-Secret)", "LEVART_SECRET_KEY=$(New-Secret)")
    [IO.File]::WriteAllLines($envFile, $values, [Text.Encoding]::ASCII)
}
$compose = @('compose', '--env-file', $envFile, '-p', $project, '-f', 'compose.yml')
docker @compose stop api
Check-LastExit
docker @compose up -d --wait db
Check-LastExit
docker @compose exec -T db psql -v ON_ERROR_STOP=1 -U levart -d levart -c 'CREATE SCHEMA IF NOT EXISTS dbo'
Check-LastExit
docker @compose build api
Check-LastExit
docker @compose run --rm api python initial_data.py
Check-LastExit
docker @compose run --rm api python /setup/seed_if_empty.py
Check-LastExit
docker @compose run --rm api python migrate_catalog.py
Check-LastExit
docker @compose run --rm api python migrate_route_positions.py
Check-LastExit
docker @compose run --rm api python import_catalog.py /catalog/osm-moscow.json
Check-LastExit
docker @compose run --rm api python import_catalog.py /catalog/wikipedia.json
Check-LastExit
docker @compose up -d api
Check-LastExit
$port = if ($env:LEVART_API_PORT) { $env:LEVART_API_PORT } else { '8080' }
Write-Host "Сервер Levart запущен: http://127.0.0.1:$port/docs"
