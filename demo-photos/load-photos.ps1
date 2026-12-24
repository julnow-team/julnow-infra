#requires -Version 7
# Puts the photos of this folder on the demo listings. Needs the Gateway, auth-service and listing-service.
# Run it again any time, photos that are already up are not sent twice.
#   $env:JULNOW_DEMO_PASSWORD = '<demo password>'; .\load-photos.ps1
param(
    [string]$Password = $env:JULNOW_DEMO_PASSWORD,
    [string]$Gateway = 'http://localhost:8090'
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
if (-not $Password) { throw 'Set JULNOW_DEMO_PASSWORD or use -Password' }

# Listing title and the file name start of its photos
$owners = [ordered]@{
    'owner.dara@example.com'  = [ordered]@{
        'Studio room near AEON Mall'     = 'room'
        'ខុនដូ 1 បន្ទប់គេង នៅ BKK1'        = 'condo'
        'Family apartment in Toul Kork'  = 'apartment'
        'Riverside hotel in Siem Reap'   = 'hotel'
        'Beach resort bungalow'          = 'resort'
        'វីឡាមានអាងហែលទឹក នៅកំពត'      = 'villa'
        'Honda PCX for daily rent'       = 'moto'
        'Toyota Prius with air con'      = 'car'
        'Mountain bike for Angkor'       = 'bike'
        'Condo near Olympic Stadium'     = 'olympic'
    }
    # Same photos on purpose, the admin review shows them as duplicates
    'owner.vuthy@example.com' = [ordered]@{ 'Cheap condo, call me now' = 'olympic' }
}

# The error code of the API, or the message when there is no answer body
function Get-ErrorText($err) {
    try { return ($err.ErrorDetails.Message | ConvertFrom-Json).code } catch { return $err.Exception.Message }
}

foreach ($email in $owners.Keys) {
    try {
        $body = @{ login = $email; password = $Password } | ConvertTo-Json
        $token = (Invoke-RestMethod "$Gateway/api/auth/login" -Method Post -ContentType 'application/json' -Body $body).accessToken
    } catch {
        Write-Host "$email : login failed ($(Get-ErrorText $_))"
        continue
    }
    $auth = @{ Authorization = "Bearer $token" }

    $mine = @()
    $page = 0
    do {
        $result = Invoke-RestMethod "$Gateway/api/listings/mine?page=$page&size=50" -Headers $auth
        $mine += $result.items
        $page++
    } while ($page -lt $result.totalPages)

    foreach ($title in $owners[$email].Keys) {
        $listing = $mine | Where-Object title -eq $title | Select-Object -First 1
        if (-not $listing) { Write-Host "$title : not found"; continue }

        $files = @(Get-ChildItem $PSScriptRoot -Filter "$($owners[$email][$title])-*.jpg" | Sort-Object Name)
        $url = "$Gateway/api/listings/$($listing.id)/photos"
        try {
            $photos = @((Invoke-RestMethod "$Gateway/api/listings/mine/$($listing.id)" -Headers $auth).photos)
            $uploaded = @($photos | Where-Object url -like '/api/listings/photos/*').Count

            # New photos go in first, so a failed run never leaves a listing without any
            $added = 0
            for ($i = $uploaded; $i -lt $files.Count; $i++) {
                Invoke-RestMethod $url -Method Post -Headers $auth -Form @{ file = $files[$i] } | Out-Null
                $added++
            }
            $old = @($photos | Where-Object url -like 'https://picsum.photos/*')
            foreach ($photo in $old) {
                Invoke-RestMethod "$url/$($photo.id)" -Method Delete -Headers $auth | Out-Null
            }
            Write-Host "$title : $added uploaded, $($old.Count) picsum removed"
        } catch {
            Write-Host "$title : failed ($(Get-ErrorText $_))"
        }
    }
}
