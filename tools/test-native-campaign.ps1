param([ValidateSet('HashLink', 'Hxcpp')][string]$Backend = 'HashLink')

$ErrorActionPreference = 'Stop'
$project = Join-Path (Split-Path -Parent $PSScriptRoot) 'haxe'
if (!(Test-Path -LiteralPath (Join-Path $project 'assets/casts/lev7/161.png'))) {
    throw 'Prepare the campaign assets with tools/prepare-haxe-assets.ps1 first.'
}
if (!(Test-Path -LiteralPath (Join-Path (Split-Path -Parent $PSScriptRoot) 'source-assets/video/win07.mp4'))) {
    throw 'Restore the campaign videos from source-assets/video first.'
}

$target = if ($Backend -eq 'Hxcpp') { 'windows' } else { 'hl' }
Push-Location $project
try {
    haxelib run lime build $target -64 -debug -Dnative_campaign_smoke
    if ($LASTEXITCODE -ne 0) { throw "$Backend campaign test build failed ($LASTEXITCODE)" }
} finally {
    Pop-Location
}

$output = Join-Path $project 'export/native-campaign-smoke'
$bin = Join-Path $output "$target/bin"
$run = Join-Path $output ("runs/$target-" + [guid]::NewGuid())
New-Item -ItemType Directory -Force -Path $run | Out-Null
$stdout = Join-Path $run 'stdout.txt'
$stderr = Join-Path $run 'stderr.txt'
$originalSaveDir = $env:SONCIN_SMOKE_SAVE_DIR
try {
    $env:SONCIN_SMOKE_SAVE_DIR = Join-Path $run 'save'
    $process = Start-Process -FilePath (Join-Path $bin 'SonCinCampaignSmoke.exe') -WorkingDirectory $bin `
        -PassThru -RedirectStandardOutput $stdout -RedirectStandardError $stderr
} finally {
    $env:SONCIN_SMOKE_SAVE_DIR = $originalSaveDir
}

Write-Host "Running the $Backend campaign. Logs: $run"
if (!$process.WaitForExit(450000)) {
    $process.Kill()
    throw "$Backend campaign did not exit in time. Logs: $run"
}
Get-Content -LiteralPath $stdout, $stderr
if ($process.ExitCode -ne 0 -or !(Select-String -LiteralPath $stdout -SimpleMatch 'PASS: native campaign' -Quiet)) {
    throw "$Backend campaign test failed ($($process.ExitCode)). Logs: $run"
}
