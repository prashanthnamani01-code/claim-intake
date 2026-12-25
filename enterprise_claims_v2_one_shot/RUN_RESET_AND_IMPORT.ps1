$ErrorActionPreference = "Stop"

$PackageRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$Psql = "C:\Program Files\PostgreSQL\19\bin\psql.exe"
$Database = "agentic_ai_db"
$HostName = "localhost"
$Port = "5432"
$DbUser = "postgres"

if (-not (Test-Path $Psql)) {
    throw "psql.exe not found at: $Psql. Edit the `$Psql variable in this file to match your PostgreSQL installation."
}

Write-Host ""
Write-Host "WARNING: THIS WILL DELETE ALL OBJECTS AND DATA IN THE PUBLIC SCHEMA" -ForegroundColor Red
Write-Host "Database: $Database on $HostName`:$Port"
Write-Host "The script will then recreate the schema and load the CSV data bundled in this ZIP."
Write-Host ""
$confirmation = Read-Host "Type RESET to continue"
if ($confirmation -cne "RESET") {
    Write-Host "Cancelled. No database changes were made."
    exit 1
}

$Template = Join-Path $PackageRoot "sql\reset_and_import.psql"
$TempScript = Join-Path $PackageRoot (".claims_reset_" + [guid]::NewGuid().ToString("N") + ".psql")
$EscapedRoot = $PackageRoot.Replace("\", "/").Replace("'", "''")

try {
    $Content = Get-Content -LiteralPath $Template -Raw
    $Content = $Content.Replace("__PACKAGE_ROOT__", $EscapedRoot)
    [System.IO.File]::WriteAllText($TempScript, $Content, (New-Object System.Text.UTF8Encoding($false)))

    Write-Host ""
    Write-Host "Starting destructive reset and import..." -ForegroundColor Yellow
    & $Psql -h $HostName -p $Port -U $DbUser -d $Database -v ON_ERROR_STOP=1 -f $TempScript

    if ($LASTEXITCODE -ne 0) {
        throw "psql failed with exit code $LASTEXITCODE. Stop here and inspect the error. Do not rerun blindly."
    }

    Write-Host ""
    Write-Host "RESET + IMPORT COMPLETED." -ForegroundColor Green
    Write-Host "Review the row counts printed above. Header-only incident/party/estimate/transaction templates were not imported."
}
finally {
    if (Test-Path $TempScript) {
        Remove-Item -LiteralPath $TempScript -Force
    }
}
