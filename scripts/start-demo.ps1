#requires -Version 7
# Starts the backend for the demo: Postgres, auth, listing, booking, gateway. Stop it with stop-demo.ps1.
# Settings come from the environment, or from julnow-infra\.env (git-ignored), one per line:
#   INTERNAL_API_SECRET=<your own text, 32 characters or more>
#   PHOTOS_DIR=D:\julnow\photos
#   DEMO_BIND_ADDRESS=0.0.0.0   (optional, opens the gateway to the network for a phone on the Wi-Fi)
# After a pull, or on a new laptop, build first:  .\start-demo.ps1 -Build
# First run must be on the demo laptop; checks /actuator/health of all 4 services.
param([switch]$Build)
$ErrorActionPreference = 'Stop'

$infra = Split-Path $PSScriptRoot
$root = Split-Path $infra
$compose = Join-Path $infra 'docker-compose.yml'
$logs = Join-Path ([IO.Path]::GetTempPath()) 'julnow-demo'

$services = @(
    @{ Name = 'auth-service'; Port = 8081 }
    @{ Name = 'listing-service'; Port = 8082 }
    @{ Name = 'booking-service'; Port = 8083 }
    @{ Name = 'gateway'; Port = 8090 }
)

function Get-Setting($name, $default) {
    $value = [Environment]::GetEnvironmentVariable($name)
    $file = Join-Path $infra '.env'
    if (-not $value -and (Test-Path $file)) {
        $line = Get-Content $file | Where-Object { $_ -match "^\s*$name\s*=" } | Select-Object -First 1
        if ($line) { $value = ($line -split '=', 2)[1].Trim().Trim('"', "'") }
    }
    if (-not $value) { $value = $default }
    if (-not $value) { throw "$name is not set. Set it in the environment or in $file" }
    return $value
}

function Get-Jar($name) {
    Get-ChildItem (Join-Path $root "julnow-$name\build\libs") -Filter '*.jar' -ErrorAction SilentlyContinue |
        Where-Object Name -NotLike '*-plain.jar' | Sort-Object LastWriteTime | Select-Object -Last 1
}

function Test-Up($port) {
    try { return (Invoke-RestMethod "http://127.0.0.1:$port/actuator/health" -TimeoutSec 3).status -eq 'UP' }
    catch { return $false }
}

# Settings first, so nothing starts when one is missing
$secret = Get-Setting 'INTERNAL_API_SECRET'
if ($secret.Length -lt 32) { throw 'INTERNAL_API_SECRET must have 32 characters or more' }
$photos = Get-Setting 'PHOTOS_DIR'
if (-not [IO.Path]::IsPathFullyQualified($photos)) { throw 'PHOTOS_DIR must be a full path, like D:\julnow\photos' }
if (-not (Test-Path $photos -PathType Container)) { throw "PHOTOS_DIR does not exist: $photos" }
$gatewayAddress = Get-Setting 'DEMO_BIND_ADDRESS' '127.0.0.1'
if ($gatewayAddress -notin '127.0.0.1', '0.0.0.0') { throw 'DEMO_BIND_ADDRESS must be 127.0.0.1 or 0.0.0.0' }

if ($Build) {
    foreach ($s in $services) {
        Write-Host "$($s.Name) : building"
        Push-Location (Join-Path $root "julnow-$($s.Name)")
        try { .\gradlew.bat bootJar --quiet --no-daemon } finally { Pop-Location }
        if ($LASTEXITCODE -ne 0) { throw "$($s.Name) : build failed" }
    }
}

# Postgres
docker info *> $null
if ($LASTEXITCODE -ne 0) { throw 'Docker is not running. Open Docker Desktop and wait for "Engine running"' }
docker compose -f $compose up -d postgres
if ($LASTEXITCODE -ne 0) { throw 'Postgres did not start' }
$ready = $false
for ($i = 0; $i -lt 30 -and -not $ready; $i++) {
    docker compose -f $compose exec -T postgres pg_isready -U julnow *> $null
    $ready = $LASTEXITCODE -eq 0
    if (-not $ready) { Start-Sleep 2 }
}
if (-not $ready) { throw 'Postgres is not ready after a minute' }
Write-Host 'postgres : ready' -ForegroundColor Green

# Services, each one waits until the one before is up
New-Item $logs -ItemType Directory -Force | Out-Null
$oldSecret = $env:INTERNAL_API_SECRET
$oldPhotos = $env:PHOTOS_DIR
$oldCron = $env:JULNOW_BILLING_CRON
try {
    $env:INTERNAL_API_SECRET = $secret
    $env:PHOTOS_DIR = $photos
    # No hourly billing job in the demo, the presenter runs it (DEMO.md)
    $env:JULNOW_BILLING_CRON = '-'

    foreach ($s in $services) {
        # Only the gateway may be opened to the network, the others trust its X-User-* headers
        $address = $s.Name -eq 'gateway' ? $gatewayAddress : '127.0.0.1'
        $running = Get-NetTCPConnection -LocalPort $s.Port -State Listen -ErrorAction SilentlyContinue
        if ($running) {
            if (-not (Test-Up $s.Port)) { throw "$($s.Name) : port $($s.Port) is used by another program" }
            Write-Host "$($s.Name) : something is already up on $($s.Port), left as it is" -ForegroundColor Yellow
            if ($address -eq '127.0.0.1' -and $running.LocalAddress -ne '127.0.0.1') {
                Write-Host "$($s.Name) : is open to the network, stop it and run this script again" -ForegroundColor Red
            } elseif ($address -eq '0.0.0.0' -and $running.LocalAddress -eq '127.0.0.1') {
                Write-Host "$($s.Name) : answers only on this laptop, stop it and run this script again" -ForegroundColor Red
            }
            continue
        }

        $jar = Get-Jar $s.Name
        if (-not $jar) { throw "$($s.Name) : no jar yet, run .\start-demo.ps1 -Build" }
        $lastCommit = git -C (Join-Path $root "julnow-$($s.Name)") log -1 --format=%cI
        if ($lastCommit -and $jar.LastWriteTime -lt [DateTimeOffset]::Parse($lastCommit).LocalDateTime) {
            Write-Host "$($s.Name) : the jar is older than the code, use -Build" -ForegroundColor Yellow
        }

        # Own window for each service. The login codes are in the auth-service window and log
        $log = Join-Path $logs "$($s.Name).log"
        $process = Start-Process java -PassThru -WorkingDirectory $logs -ArgumentList @(
            '-Xmx300m', '-Dspring.profiles.active=dev', "-Dserver.address=$address",
            "`"-Dlogging.file.name=$log`"", '-jar', "`"$($jar.FullName)`"")

        $deadline = (Get-Date).AddMinutes(2)
        while (-not (Test-Up $s.Port)) {
            if ($process.HasExited) { throw "$($s.Name) : stopped at start, see $log" }
            if ((Get-Date) -gt $deadline) { throw "$($s.Name) : not up after 2 minutes, see $log" }
            Start-Sleep 2
        }
        Write-Host "$($s.Name) : up on $($s.Port)" -ForegroundColor Green
    }
} finally {
    $env:INTERNAL_API_SECRET = $oldSecret
    $env:PHOTOS_DIR = $oldPhotos
    $env:JULNOW_BILLING_CRON = $oldCron
}

if ((Get-NetTCPConnection -LocalPort 8090 -State Listen).LocalAddress -ne '127.0.0.1') {
    Write-Host 'The gateway is open to the network, use it only on your own Wi-Fi' -ForegroundColor Yellow
}
Write-Host "Ready. Logs: $logs"
