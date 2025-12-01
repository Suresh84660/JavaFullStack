#!/usr/bin/env pwsh
# Clean bootstrap script: detect tools, download Maven if missing, build backend, start JAR, build frontend if Node present
$ErrorActionPreference = 'Stop'

function Get-JavaVersion {
  try {
    # java -version often returns non-zero exit code; capture output regardless
    $out = & java -version 2>&1
    $txt = ($out -join "`n")
    Write-Host "DEBUG: java -version output:"; Write-Host $txt
    if ($txt -match 'version "([0-9]+)') { Write-Host "DEBUG: matched major=$matches[1]"; return [int]$matches[1] }
    return $null
  } catch { return $null }
}

Write-Host "Checking environment..."
$diag = Join-Path $PSScriptRoot 'diag_java.ps1'
if (Test-Path $diag) { Write-Host 'Running diag_java for debugging...'; & $diag }
$javaMajor = Get-JavaVersion
$hasJava = $false
if ($javaMajor -ne $null -and $javaMajor -ge 17) { $hasJava = $true }

$hasMvn = $false; try { & mvn -v > $null 2>&1; if ($LASTEXITCODE -eq 0) { $hasMvn = $true } } catch { $hasMvn = $false }
$hasNode = $false; try { & node -v > $null 2>&1; if ($LASTEXITCODE -eq 0) { $hasNode = $true } } catch { $hasNode = $false }
$hasDocker = $false; try { & docker --version > $null 2>&1; if ($LASTEXITCODE -eq 0) { $hasDocker = $true } } catch { $hasDocker = $false }

Write-Host "Java found:`t$hasJava (major:$javaMajor)"
Write-Host "Maven found:`t$hasMvn"
Write-Host "Node found:`t$hasNode"
Write-Host "Docker found:`t$hasDocker"

if (-not $hasJava) { Write-Host "Java (JDK 17+) is required. Install JDK17 and re-run." -ForegroundColor Yellow; exit 1 }

$mvnCmd = 'mvn'
if (-not $hasMvn) {
  Write-Host 'Maven not found. Downloading Apache Maven 3.9.5 into .\tools...'
  $toolsDir = Join-Path $PSScriptRoot 'tools'
  $mvnDir = Join-Path $toolsDir 'apache-maven-3.9.5'
  if (-not (Test-Path $mvnDir)) {
    New-Item -ItemType Directory -Path $toolsDir -Force | Out-Null
    $zipUrl = 'https://dlcdn.apache.org/maven/maven-3/3.9.5/binaries/apache-maven-3.9.5-bin.zip'
    $zipPath = Join-Path $toolsDir 'maven.zip'
    Invoke-WebRequest -Uri $zipUrl -OutFile $zipPath
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory($zipPath,$toolsDir)
    Remove-Item $zipPath
  }
  $mvnCmd = Join-Path $mvnDir 'bin\mvn.cmd'
  Write-Host "Using $mvnCmd"
}

Write-Host 'Building backend with Maven...'
Push-Location (Join-Path $PSScriptRoot 'backend')
& $mvnCmd -B -DskipTests package
if ($LASTEXITCODE -ne 0) { Write-Host 'Maven build failed' -ForegroundColor Red; Pop-Location; exit $LASTEXITCODE }
Pop-Location

Write-Host 'Backend built. Locating JAR...'
$jar = Get-ChildItem -Path (Join-Path $PSScriptRoot 'backend\target') -Filter '*-0.0.1-SNAPSHOT.jar' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $jar) { $jar = Get-ChildItem -Path (Join-Path $PSScriptRoot 'backend\target') -Filter '*.jar' -Recurse | Where-Object { $_.Name -notlike '*original*' } | Select-Object -First 1 }
if ($jar) { Write-Host "Starting backend JAR: $($jar.FullName)"; Start-Process -FilePath 'java' -ArgumentList '-jar',$jar.FullName -NoNewWindow } else { Write-Host 'Could not find JAR' -ForegroundColor Red }

if ($hasNode) { Write-Host 'Building frontend...'; Push-Location (Join-Path $PSScriptRoot 'frontend'); if (Test-Path package-lock.json) { npm ci } else { npm install }; npm run build; Pop-Location } else { Write-Host 'Node not found: skipping frontend build' }

Write-Host 'Done.'
