# Switch every JulNow repo to main and pull the latest code.
# A repo with uncommitted changes is skipped, so your work is safe.
# Works from any folder: it looks for the repos next to julnow-infra.

$root = (Resolve-Path "$PSScriptRoot\..\..").Path
$repos = "julnow-infra", "julnow-gateway", "julnow-auth-service", "julnow-listing-service",
         "julnow-booking-service", "julnow-admin-web", "julnow-mobile"

foreach ($r in $repos) {
    $dir = Join-Path $root $r
    if (-not (Test-Path $dir)) {
        Write-Host "$r : not found, run clone-all.ps1" -ForegroundColor Yellow
        continue
    }
    if (git -C $dir status --porcelain --untracked-files=no) {
        Write-Host "$r : has uncommitted changes, skipped" -ForegroundColor Yellow
        continue
    }
    git -C $dir checkout main --quiet
    if ($LASTEXITCODE -eq 0) { git -C $dir pull --prune --quiet }
    if ($LASTEXITCODE -eq 0) {
        Write-Host "$r : on main, up to date" -ForegroundColor Green
    } else {
        Write-Host "$r : failed, see the message above" -ForegroundColor Red
    }
}
