param([string]$Client = 'C:\Program Files (x86)\World of Warcraft\_forever_')

$addons = Join-Path $Client 'Interface\AddOns'
if (-not (Test-Path $addons)) { throw "$addons does not exist" }
$target = Join-Path $addons 'PartyScroll'
New-Item -ItemType Directory -Force $target | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'PartyScroll\*') $target -Force
"installed to $target"
