# Clean Maven download and extraction
$ErrorActionPreference = 'Stop'

$tools = 'C:\sure\javafullstack\tools'
$zip = Join-Path $tools 'maven.zip'
$mvndir = Join-Path $tools 'apache-maven-3.9.5'

if (-not (Test-Path $tools)) {
  New-Item -ItemType Directory -Path $tools | Out-Null
}

Write-Host "Downloading Maven..."
$uri = 'https://dlcdn.apache.org/maven/maven-3/3.9.5/binaries/apache-maven-3.9.5-bin.zip'

# Use System.Net.ServicePointManager to allow downloads
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor [System.Net.SecurityProtocolType]::Tls12

$client = New-Object System.Net.WebClient
$client.DownloadFile($uri, $zip)

Write-Host "Extracting $zip to $tools..."
Expand-Archive -Path $zip -DestinationPath $tools -Force
Remove-Item $zip

Write-Host "Maven extracted."
Get-ChildItem -Path $mvndir | Select-Object Name
