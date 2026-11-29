# Clone all JulNow repos into the current folder.
# Run it from the folder where you want them, for example D:\julnow

$repos = "julnow-infra", "julnow-gateway", "julnow-auth-service", "julnow-listing-service",
         "julnow-booking-service", "julnow-admin-web", "julnow-mobile"

foreach ($r in $repos) {
    if (Test-Path $r) {
        Write-Host "$r : already here, skipped" -ForegroundColor Yellow
        continue
    }
    git clone "https://github.com/julnow-team/$r.git"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "$r : clone failed (check gh auth status)" -ForegroundColor Red
    }
}
