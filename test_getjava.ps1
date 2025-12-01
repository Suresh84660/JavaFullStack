function Get-JavaVersion {
  try {
    $out = & java -version 2>&1
    $s = $out -join "`n"
    Write-Host "DBG S=[$s]"
    if ($s -match 'version "([0-9]+)') { Write-Host "DBG MATCH=$matches[1]"; return [int]$matches[1] }
    return $null
  } catch { return $null }
}
$v = Get-JavaVersion
Write-Host "RETURNED:" $v
