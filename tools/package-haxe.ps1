param([ValidateSet('Windows', 'WindowsHxcpp', 'HTML5', 'Both')][string]$Target = 'Both')

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $root 'dist'
$clips = @('mmjen', 'mavijen', 'jen', 'dus') + @(1..7 | ForEach-Object { 'win{0:00}' -f $_ })
foreach ($clip in $clips) {
    if (!(Test-Path -LiteralPath (Join-Path $root "source-assets/video/$clip.mp4") -PathType Leaf)) {
        throw "Missing $clip.mp4. Restore it from source-assets/video before packaging."
    }
}
New-Item -ItemType Directory -Force -Path $dist | Out-Null

function Confirm-Cutscenes([string]$Bin) {
    foreach ($clip in $clips) {
        if (!(Test-Path -LiteralPath (Join-Path $Bin "assets/video/$clip.mp4") -PathType Leaf)) {
            throw "Missing $clip.mp4 in $Bin"
        }
    }
}

Push-Location (Join-Path $root 'haxe')
try {
    if ($Target -in 'Windows', 'WindowsHxcpp', 'Both') {
        if ($Target -eq 'WindowsHxcpp') {
            $limeTarget = 'windows'
            $archive = 'SonCin-Windows-x64-hxcpp.zip'
            $requiredFiles = 'SonCin.exe', 'lime.ndll'
        } else {
            $limeTarget = 'hl'
            $archive = 'SonCin-Windows-x64.zip'
            $requiredFiles = 'SonCin.exe', 'hlboot.dat', 'lime.hdll'
        }

        haxelib run lime build $limeTarget -64 -release
        if ($LASTEXITCODE -ne 0) { throw "Windows build for $limeTarget failed ($LASTEXITCODE)" }
        $bin = Join-Path $PWD "export/$limeTarget/bin"
        foreach ($required in $requiredFiles) {
            if (!(Test-Path -LiteralPath (Join-Path $bin $required))) { throw "Missing $required in $bin" }
        }
        Confirm-Cutscenes $bin
        Compress-Archive -Path (Join-Path $bin '*') -DestinationPath (Join-Path $dist $archive) -Force
    }
    if ($Target -in 'HTML5', 'Both') {
        haxelib run lime build html5 -release
        if ($LASTEXITCODE -ne 0) { throw 'HTML5 build failed' }
        $bin = Join-Path $PWD 'export/html5/bin'
        Confirm-Cutscenes $bin
        Compress-Archive -Path (Join-Path $bin '*') -DestinationPath (Join-Path $dist 'SonCin-HTML5.zip') -Force
    }
} finally {
    Pop-Location
}
