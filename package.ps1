$dist = Join-Path $PSScriptRoot 'dist'
Remove-Item $dist -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $dist | Out-Null
$zip = Join-Path $dist 'PartyScroll.zip'
Compress-Archive -Force -DestinationPath $zip -Path (Join-Path $PSScriptRoot 'PartyScroll')
$version = (Select-String -Path (Join-Path $PSScriptRoot 'PartyScroll\PartyScroll.toc') -Pattern '^## Version: (.+)$').Matches[0].Groups[1].Value.Trim()
"packaged $zip (version $version)"
