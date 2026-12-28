param([ValidateRange(1, 65535)][int]$Port = 8087)

$ErrorActionPreference = 'Stop'
$project = Join-Path (Split-Path -Parent $PSScriptRoot) 'haxe'
if (!(Test-Path -LiteralPath (Join-Path $project 'assets/casts/lev7/161.png'))) {
    throw 'Prepare the campaign assets with tools/prepare-haxe-assets.ps1 first.'
}
if (!(Test-Path -LiteralPath (Join-Path (Split-Path -Parent $PSScriptRoot) 'source-assets/video/win07.mp4'))) {
    throw 'Restore the campaign videos from source-assets/video first.'
}

Push-Location $project
try {
    haxelib run lime build html5 -release -Dcampaign_smoke
    if ($LASTEXITCODE -ne 0) { throw "HTML5 campaign test build failed ($LASTEXITCODE)" }
} finally {
    Pop-Location
}

$bin = Join-Path $project 'export/html5-campaign-smoke/html5/bin'
Write-Host "Open http://127.0.0.1:$Port/ and press Enter or click Başlat to start."
npx --yes http-server@14.1.1 $bin -a 127.0.0.1 -p $Port -c-1
if ($LASTEXITCODE -ne 0) { throw "HTML5 test server failed ($LASTEXITCODE)" }
