#requires -Version 7
# Opens psql in the local Postgres, for one database. The password comes from DB_PASSWORD and is never shown.
#   $env:DB_PASSWORD = '<your password>'
#   .\db-shell.ps1 auth
#   .\db-shell.ps1 listing -Sql "select count(*) from listings"
param(
    [Parameter(Mandatory)][ValidateSet('auth', 'listing', 'booking')][string]$Service,
    [string]$Sql
)

if (-not $env:DB_PASSWORD) { throw 'Set $env:DB_PASSWORD first, see docs/DB-MAP.md' }

$compose = Join-Path (Split-Path $PSScriptRoot) 'docker-compose.yml'
$old = $env:PGPASSWORD
try {
    # Only the name goes on the command line, docker takes the value from here
    $env:PGPASSWORD = $env:DB_PASSWORD
    $options = @('exec', '-e', 'PGPASSWORD')
    if ($Sql) { $options += '-T' }
    # Host "postgres", because localhost in the container never asks for the password
    $psql = @('psql', '-h', 'postgres', '-U', 'julnow', '-d', "julnow_$Service")
    if ($Sql) { $psql += '-c', $Sql }
    docker compose -f $compose @options postgres @psql
} finally {
    $env:PGPASSWORD = $old
}
exit $LASTEXITCODE
