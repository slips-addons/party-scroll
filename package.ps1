$dist = Join-Path $PSScriptRoot 'dist'
Remove-Item $dist -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $dist | Out-Null
$zip = Join-Path $dist 'PartyScroll.zip'
# Windows' own tar writes forward-slash paths, which unzip correctly on a Mac too; Compress-Archive does not
& "$env:SystemRoot\System32\tar.exe" -a -c -f $zip -C $PSScriptRoot PartyScroll
if ($LASTEXITCODE -ne 0) { throw 'tar failed' }
$version = (Select-String -Path (Join-Path $PSScriptRoot 'PartyScroll\PartyScroll.toc') -Pattern '^## Version: (.+)$').Matches[0].Groups[1].Value.Trim()
"packaged $zip (version $version)"
