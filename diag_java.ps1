$out = & java -version 2>&1
Write-Host "OUT COUNT: $($out.Count)"
for ($i=0; $i -lt $out.Count; $i++) {
	Write-Host "[$i] => $($out[$i])"
}

Write-Host "--- RAW OUT (as single string) ---"
$s = $out -join "`n"
Write-Host $s

if ($s -match 'version "([0-9]+)') { Write-Host "REGEX MATCH: $($matches[1])" } else { Write-Host "REGEX NO MATCH" }
