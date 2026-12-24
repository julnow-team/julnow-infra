#requires -Version 7
# Stops the services that start-demo.ps1 started. Postgres keeps running.
$root = Split-Path (Split-Path $PSScriptRoot)
$java = @(Get-CimInstance Win32_Process -Filter "Name = 'java.exe'")

foreach ($name in 'gateway', 'booking-service', 'listing-service', 'auth-service') {
    # Only the jar of this service, never another Java program
    $jar = Join-Path $root "julnow-$name\build\libs\"
    $found = @($java | Where-Object { $_.CommandLine -and $_.CommandLine.Contains("-jar `"$jar", 'OrdinalIgnoreCase') })
    if (-not $found) { Write-Host "$name : not running"; continue }
    foreach ($p in $found) {
        try {
            Stop-Process -Id $p.ProcessId -Force -ErrorAction Stop
            Write-Host "$name : stopped" -ForegroundColor Green
        } catch {
            Write-Host "$name : could not stop ($($_.Exception.Message))" -ForegroundColor Red
        }
    }
}
Write-Host 'Postgres is still running. To stop it too: docker compose stop postgres (in julnow-infra)'
