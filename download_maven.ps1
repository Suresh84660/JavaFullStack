$tools='C:\sure\javafullstack\tools'
if (-not (Test-Path $tools)) { New-Item -ItemType Directory -Path $tools | Out-Null }
$zip='C:\sure\javafullstack\tools\maven.zip'
$uri = 'https://dlcdn.apache.org/maven/maven-3/3.9.5/binaries/apache-maven-3.9.5-bin.zip'
Write-Host "Downloading $uri to $zip"
Invoke-WebRequest -Uri $uri -OutFile $zip
Write-Host "Extracting $zip to $tools"
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::ExtractToDirectory($zip,$tools)
Remove-Item $zip
Write-Host 'Maven downloaded and extracted.'
