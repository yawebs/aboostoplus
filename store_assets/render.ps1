# Exports every frame of screenshots.html as a PNG into .\out using headless
# Chrome (or Edge). Run from anywhere:  powershell -File store_assets\render.ps1
$ErrorActionPreference = 'Stop'

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$html = (Join-Path $here 'screenshots.html') -replace '\\', '/'
$out  = Join-Path $here 'out'
New-Item -ItemType Directory -Force $out | Out-Null

$browser = @(
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $browser) { throw 'Chrome or Edge not found.' }

$mockups = (Join-Path $here 'mockups.html') -replace '\\', '/'
$appstore = (Join-Path $here 'app-store.html') -replace '\\', '/'

$frames = @(1..8 | ForEach-Object { @{ page = $html; id = "s$_"; file = ('phone-{0:D2}.png' -f $_); size = '1080,1920' } }) +
          @{ page = $html; id = 'feature'; file = 'feature-graphic.png'; size = '1024,500' } +
          # Galaxy-style device mockups (mockups.html)
          @{ page = $mockups; id = 'hero';   file = 'mockup-hero.png';   size = '2400,1600' } +
          @{ page = $mockups; id = 'duo';    file = 'mockup-duo.png';    size = '2400,1600' } +
          @{ page = $mockups; id = 'tilt';   file = 'mockup-tilt.png';   size = '1600,2000' } +
          @{ page = $mockups; id = 'lineup'; file = 'mockup-lineup.png'; size = '3200,1400' } +
          @{ page = $mockups; id = 'studio'; file = 'mockup-studio.png'; size = '2400,1600' } +
          # App Store (app-store.html): iPhone 1179x2556, iPad 2732x2048
          @(1..8 | ForEach-Object { @{ page = $appstore; id = "s$_";      file = ('appstore-iphone-{0:D2}.png' -f $_); size = '1179,2556' } }) +
          @(1..8 | ForEach-Object { @{ page = $appstore; id = "ipad-s$_"; file = ('appstore-ipad-{0:D2}.png' -f $_);   size = '2732,2048' } })

foreach ($f in $frames) {
  $png = Join-Path $out $f.file
  & $browser --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files `
    --force-device-scale-factor=1 --window-size=$($f.size) --virtual-time-budget=8000 `
    --screenshot="$png" "file:///$($f.page)#$($f.id)" 2>$null | Out-Null
  Write-Host "  $($f.file)"
}
Write-Host "Done -> $out"
