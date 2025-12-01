#!/usr/bin/env pwsh
# Automated Backend Build using Docker (if available) or with local Maven

$ErrorActionPreference = 'Stop'

Write-Host "================================"
Write-Host "Backend Build Script"
Write-Host "================================"

$projectRoot = 'C:\sure\javafullstack'
$backendDir = Join-Path $projectRoot 'backend'

# Check for Docker
$hasDocker = $false
try {
  & docker --version > $null 2>&1
  if ($LASTEXITCODE -eq 0) { $hasDocker = $true }
} catch {}

if ($hasDocker) {
  Write-Host "Docker is available. Building backend in Docker container..."
  Push-Location $projectRoot
  
  Write-Host "Building Docker image for backend..."
  & docker build -f backend/Dockerfile -t booking-backend:latest backend/
  
  if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Backend built successfully in Docker"
    Write-Host "To run: docker run -p 8080:8080 booking-backend:latest"
  } else {
    Write-Host "❌ Docker build failed"
    exit 1
  }
  
  Pop-Location
} else {
  Write-Host "Docker not available. Checking for Maven..."
  
  $mvnPaths = @(
    'C:\sure\javafullstack\tools\apache-maven-3.9.5\bin\mvn.cmd',
    (Get-Command mvn -ErrorAction SilentlyContinue).Source
  ) | Where-Object { Test-Path $_ }
  
  if ($mvnPaths.Count -eq 0) {
    Write-Host "❌ Maven not found locally or on PATH"
    Write-Host ""
    Write-Host "To build the backend manually:"
    Write-Host "1. Download Maven 3.9.5 from:"
    Write-Host "   https://archive.apache.org/dist/maven/maven-3/3.9.5/binaries/apache-maven-3.9.5-bin.zip"
    Write-Host ""
    Write-Host "2. Extract to: C:\sure\javafullstack\tools\apache-maven-3.9.5"
    Write-Host ""
    Write-Host "3. Build the backend:"
    Write-Host "   cd $backendDir"
    Write-Host "   C:\sure\javafullstack\tools\apache-maven-3.9.5\bin\mvn.cmd clean package -DskipTests"
    Write-Host ""
    Write-Host "4. Run the backend JAR:"
    Write-Host "   java -jar target/booking-backend-0.0.1-SNAPSHOT.jar"
    exit 1
  }
  
  $mvn = $mvnPaths[0]
  Write-Host "Using Maven: $mvn"
  
  Write-Host "Building backend with Maven..."
  Push-Location $backendDir
  & $mvn clean package -DskipTests -X 2>&1 | Tee-Object -FilePath build.log
  
  if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Backend built successfully"
    $jar = Get-ChildItem -Path 'target' -Filter '*-SNAPSHOT.jar' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($jar) {
      Write-Host "JAR file: $($jar.FullName)"
      Write-Host ""
      Write-Host "To run the backend:"
      Write-Host "  java -jar $($jar.Name)"
    }
  } else {
    Write-Host "❌ Maven build failed. See build.log for details."
    exit 1
  }
  
  Pop-Location
}

Write-Host ""
Write-Host "================================"
Write-Host "Build Complete!"
Write-Host "================================"
