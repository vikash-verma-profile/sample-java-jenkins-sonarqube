# Run full Java lab flow on your machine (no Jenkins required)
# Usage (from secure-app/):
#   .\scripts\run-local.ps1
#   $env:SONAR_TOKEN="sqp_..." ; .\scripts\run-local.ps1

param(
    [string]$SonarHost = $env:SONAR_HOST,
    [string]$SonarToken = $env:SONAR_TOKEN,
    [switch]$SkipSonar,
    [switch]$SkipDependencyCheck
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

if (-not $SonarHost) { $SonarHost = "http://localhost:9000" }

Write-Host "==> Project: $ProjectRoot" -ForegroundColor Cyan

Write-Host "==> Maven build & test..." -ForegroundColor Cyan
mvn -q clean compile test

if (-not $SkipSonar) {
    if (-not $SonarToken) {
        Write-Warning @"
SONAR_TOKEN is not set. Generate a token in SonarQube and run:
  `$env:SONAR_TOKEN = 'your_token'
  .\scripts\run-local.ps1
Or: .\scripts\run-local.ps1 -SkipSonar
"@
    }
    else {
        Write-Host "==> SonarQube scan ($SonarHost)..." -ForegroundColor Cyan
        mvn -q sonar:sonar "-Dsonar.host.url=$SonarHost" "-Dsonar.token=$SonarToken"
        Write-Host "==> Open dashboard: $SonarHost/dashboard?id=secure-app" -ForegroundColor Green
    }
}

if (-not $SkipDependencyCheck) {
    $dc = $env:DEPENDENCY_CHECK_HOME
    $dcBat = $null
    if ($dc) { $dcBat = Join-Path $dc "dependency-check.bat" }
    else {
        $dcCmd = Get-Command dependency-check.bat -ErrorAction SilentlyContinue
        if ($dcCmd) { $dcBat = $dcCmd.Source }
    }

    if ($dcBat -and (Test-Path $dcBat)) {
        Write-Host "==> OWASP Dependency-Check..." -ForegroundColor Cyan
        & $dcBat --project "SecureApp" --scan . --format HTML
        $report = Join-Path $ProjectRoot "dependency-check-report.html"
        if (Test-Path $report) {
            Write-Host "==> Report: $report" -ForegroundColor Green
        }
    }
    else {
        Write-Warning "dependency-check.bat not on PATH. Set DEPENDENCY_CHECK_HOME or install OWASP Dependency-Check."
    }
}

Write-Host "`n==> Local run finished." -ForegroundColor Green
