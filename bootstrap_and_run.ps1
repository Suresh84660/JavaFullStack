#!/usr/bin/env pwsh
# Bootstrap and run script for Booking Starter
# - Checks Java (>=17), Maven, Node, Docker
# - If Maven missing, downloads Apache Maven 3.9.5 into .\tools
# - Builds backend, runs jar
# - If Node present, builds frontend

$ErrorActionPreference = 'Stop'

function Get-JavaVersion {
  try {
    $out = & java -version 2>&1
    $txt = $out -join "`n"
    if ($txt -match 'version "([0-9]+)') {
      return [int]$matches[1]
    }
    return $null
  } catch {
    return $null
  }
}

Write-Host "Checking environment..."
$javaMajor = Get-JavaVersion
$hasJava = ($javaMajor -ne $null -and $javaMajor -ge 17)

$hasMvn = $false
try {
  & mvn -v > $null 2>&1
  if ($LASTEXITCODE -eq 0) { $hasMvn = $true }
} catch {
  $hasMvn = $false
}

$hasNode = $false
try {
  & node -v > $null 2>&1
  if ($LASTEXITCODE -eq 0) { $hasNode = $true }
} catch {
  $hasNode = $false
}

$hasDocker = $false
try {
  & docker --version > $null 2>&1
  if ($LASTEXITCODE -eq 0) { $hasDocker = $true }
} catch {
  $hasDocker = $false
}

Write-Host "Java found:`t$hasJava (major:$javaMajor)"
Write-Host "Maven found:`t$hasMvn"
Write-Host "Node found:`t$hasNode"
Write-Host "Docker found:`t$hasDocker"

if (-not $hasJava) {
  Write-Host "Java (JDK 17+) is required. Install JDK17 and re-run." -ForegroundColor Yellow
  exit 1
}

# Download Maven if missing
$mvnCmd = 'mvn'
if (-not $hasMvn) {
  Write-Host 'Maven not found. Downloading Apache Maven 3.9.5 into .\tools...'
  $toolsDir = Join-Path $PSScriptRoot 'tools'
  $mvnDir = Join-Path $toolsDir 'apache-maven-3.9.5'
  if (-not (Test-Path $mvnDir)) {
    New-Item -ItemType Directory -Path $toolsDir -Force | Out-Null
    $zipUrl = 'https://dlcdn.apache.org/maven/maven-3/3.9.5/binaries/apache-maven-3.9.5-bin.zip'
    $zipPath = Join-Path $toolsDir 'maven.zip'
    Write-Host "Downloading $zipUrl..."
    Invoke-WebRequest -Uri $zipUrl -OutFile $zipPath
    Write-Host "Extracting..."
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory($zipPath, $toolsDir)
    Remove-Item $zipPath
  }
  $mvnCmd = Join-Path $mvnDir 'bin\mvn.cmd'
  Write-Host "Using local Maven at: $mvnCmd"
}

# Build backend with Maven
Write-Host 'Building backend with Maven...'
Push-Location (Join-Path $PSScriptRoot 'backend')
& $mvnCmd -B -DskipTests package
if ($LASTEXITCODE -ne 0) {
  Write-Host 'Maven build failed' -ForegroundColor Red
  Pop-Location
  exit $LASTEXITCODE
}
Pop-Location

Write-Host 'Backend built. Locating JAR...'
$target = Join-Path $PSScriptRoot 'backend\target'
$jar = Get-ChildItem -Path $target -Filter '*-0.0.1-SNAPSHOT.jar' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $jar) {
  $jar = Get-ChildItem -Path $target -Filter '*.jar' -Recurse | Where-Object { $_.Name -notlike '*original*' } | Select-Object -First 1
}

if ($jar) {
  Write-Host "Starting backend JAR: $($jar.FullName)"
  Start-Process -FilePath 'java' -ArgumentList '-jar', $jar.FullName -NoNewWindow
} else {
  Write-Host 'Could not find JAR' -ForegroundColor Red
}

# Build frontend if Node available
if ($hasNode) {
  Write-Host 'Building frontend...'
  Push-Location (Join-Path $PSScriptRoot 'frontend')
  if (Test-Path package-lock.json) {
    npm ci
  } else {
    npm install
  }
  npm run build
  Pop-Location
  Write-Host 'Frontend built successfully. Output is in frontend/dist'
} else {
  Write-Host 'Node not found: skipping frontend build' -ForegroundColor Yellow
}

if ($hasDocker) {
  Write-Host "Docker present. You can run 'docker compose up --build' to run the full stack." -ForegroundColor Green
} else {
  Write-Host "Docker not present. Backend started as JAR on port 8080 (if started). Frontend dist (if built) is in frontend/dist" -ForegroundColor Green
}

Write-Host 'Done.'
