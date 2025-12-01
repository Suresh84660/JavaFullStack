# Download and extract Maven locally
$tools = 'C:\sure\javafullstack\tools'
$zip = Join-Path $tools 'maven.zip'
$mvnDir = Join-Path $tools 'apache-maven-3.9.5'

if (-not (Test-Path $tools)) {
  New-Item -ItemType Directory -Path $tools -Force | Out-Null
}

if (-not (Test-Path $mvnDir)) {
  Write-Host "Downloading Maven 3.9.5..."
  $uri = 'https://dlcdn.apache.org/maven/maven-3/3.9.5/binaries/apache-maven-3.9.5-bin.zip'
  Invoke-WebRequest -Uri $uri -OutFile $zip -ErrorAction Stop
  
  Write-Host "Extracting Maven..."
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $tools)
  Remove-Item $zip
  
  Write-Host "Maven extracted to: $mvnDir"
  Get-ChildItem -Path $mvnDir | Select-Object -First 10
}

Write-Host "Maven ready at: $mvnDir"
