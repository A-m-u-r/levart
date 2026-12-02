$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$root = (Resolve-Path '..').Path
$apk = Join-Path $root 'mobile/levart-emulator.apk'
if (-not (Test-Path -LiteralPath $apk)) { throw 'Не найден файл mobile\levart-emulator.apk.' }
$runtime = Join-Path $env:LOCALAPPDATA 'Levart'
$sdk = Join-Path $runtime 'android-sdk'
$avd = Join-Path $runtime 'avd'
$jdk = Join-Path $runtime 'jdk'
New-Item -ItemType Directory -Force $runtime, $sdk, $avd | Out-Null
$env:ANDROID_SDK_ROOT = $sdk
$env:ANDROID_HOME = $sdk
$env:ANDROID_AVD_HOME = $avd
function Check-LastExit { if ($LASTEXITCODE -ne 0) { throw "Android tool failed: $LASTEXITCODE" } }
function Download-Checked([string]$url, [string]$destination, [string]$sha256) {
    Write-Host "Загрузка: $url"
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $destination
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath $destination).Hash -ne $sha256) {
        throw 'Контрольная сумма загрузки не совпала. Повторите запуск.'
    }
}
if (-not (Test-Path (Join-Path $jdk 'bin/java.exe'))) {
    Write-Host 'Загружаем Java (первый запуск)...'
    $assets = Invoke-RestMethod -Uri 'https://api.adoptium.net/v3/assets/latest/17/hotspot?architecture=x64&image_type=jdk&os=windows&vendor=eclipse'
    $package = $assets[0].binary.package
    if (-not $package.link -or -not $package.checksum) { throw 'Не удалось получить ссылку и контрольную сумму Java.' }
    $zip = Join-Path $runtime 'jdk-download.zip'
    Download-Checked $package.link $zip $package.checksum
    $extract = Join-Path $runtime ('jdk-download-' + [guid]::NewGuid().ToString('N'))
    Expand-Archive -LiteralPath $zip -DestinationPath $extract
    $directories = @(Get-ChildItem -LiteralPath $extract -Directory)
    if ($directories.Count -ne 1 -or -not (Test-Path (Join-Path $directories[0].FullName 'bin/java.exe'))) { throw 'В архиве Java не найдена ожидаемая папка.' }
    if (Test-Path -LiteralPath $jdk) { throw 'Папка Java уже существует, но повреждена. Переименуйте папку %LOCALAPPDATA%\Levart\jdk и повторите.' }
    Move-Item -LiteralPath $directories[0].FullName -Destination $jdk
    Remove-Item -LiteralPath $zip
    Remove-Item -LiteralPath $extract
}
$env:JAVA_HOME = $jdk
$env:PATH = (Join-Path $jdk 'bin') + ';' + $env:PATH
$sdkmanager = Join-Path $sdk 'cmdline-tools/latest/bin/sdkmanager.bat'
if (-not (Test-Path -LiteralPath $sdkmanager)) {
    Write-Host 'Загружаем инструменты Android (первый запуск)...'
    $zip = Join-Path $runtime 'android-tools-download.zip'
    Download-Checked 'https://dl.google.com/android/repository/commandlinetools-win-15859902_latest.zip' $zip '90ae805d20434428bffcb699c290860f19bb5f66a67e6b330067e3de801fb04a'
    $extract = Join-Path $runtime ('android-tools-download-' + [guid]::NewGuid().ToString('N'))
    Expand-Archive -LiteralPath $zip -DestinationPath $extract
    $source = Join-Path $extract 'cmdline-tools'
    if (-not (Test-Path (Join-Path $source 'bin/sdkmanager.bat'))) { throw 'В архиве не найдены инструменты Android.' }
    $destination = Join-Path $sdk 'cmdline-tools/latest'
    if (Test-Path -LiteralPath $destination) { throw 'Папка Android SDK уже существует, но повреждена. Переименуйте cmdline-tools/latest и повторите.' }
    New-Item -ItemType Directory -Force (Split-Path -Parent $destination) | Out-Null
    Move-Item -LiteralPath $source -Destination $destination
    Remove-Item -LiteralPath $zip
    Remove-Item -LiteralPath $extract
}
$adb = Join-Path $sdk 'platform-tools/adb.exe'
$emulator = Join-Path $sdk 'emulator/emulator.exe'
$image = Join-Path $sdk 'system-images/android-34/google_apis/x86_64/source.properties'
if (-not (Test-Path $adb) -or -not (Test-Path $emulator) -or -not (Test-Path $image)) {
    Write-Host 'Загружаем Android и эмулятор. При запросе лицензии прочитайте условия и подтвердите их вручную.'
    & $sdkmanager --sdk_root=$sdk --install 'platform-tools' 'emulator' 'system-images;android-34;google_apis;x86_64'
    Check-LastExit
}
$avdManager = Join-Path $sdk 'cmdline-tools/latest/bin/avdmanager.bat'
if (-not (Test-Path (Join-Path $avd 'LevartPortable.ini'))) {
    Write-Host 'Создаём виртуальный телефон Levart...'
    'no' | & $avdManager create avd --name LevartPortable --package 'system-images;android-34;google_apis;x86_64' --device pixel_2
    Check-LastExit
}
$serial = $null
foreach ($line in (& $adb devices)) {
    if ($line -match '^(emulator-\d+)\s+device\s*$') {
        $candidate = $Matches[1]
        $name = & $adb -s $candidate emu avd name 2>$null | Select-Object -First 1
        if ($name -and $name.Trim() -eq 'LevartPortable') { $serial = $candidate; break }
    }
}
if (-not $serial) {
    Write-Host 'Запускаем виртуальный телефон...'
    Start-Process -FilePath $emulator -ArgumentList @('-avd','LevartPortable','-gpu','swiftshader_indirect','-feature','-Vulkan','-no-audio','-no-snapshot','-no-boot-anim') | Out-Null
}
Write-Host 'Ожидаем загрузки Android; это может занять несколько минут...'
for ($i = 0; $i -lt 240; $i++) {
    foreach ($line in (& $adb devices)) {
        if ($line -match '^(emulator-\d+)\s+device\s*$') {
            $candidate = $Matches[1]
            $name = & $adb -s $candidate emu avd name 2>$null | Select-Object -First 1
            if ($name -and $name.Trim() -eq 'LevartPortable') {
                $boot = & $adb -s $candidate shell getprop sys.boot_completed
                if ($boot.Trim() -eq '1') { $serial = $candidate; break }
            }
        }
    }
    if ($serial) { break }
    Start-Sleep -Seconds 2
}
if (-not $serial) { throw 'Android не загрузился. Проверьте, включена ли виртуализация, затем повторите запуск.' }
& $adb -s $serial install -r $apk
Check-LastExit
& $adb -s $serial shell am start -n 'com.levart.levart/.MainActivity'
Check-LastExit
Write-Host 'Levart запущен.'
