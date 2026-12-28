param([ValidateSet('Windows', 'HTML5', 'Both')][string]$Target = 'Both')

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Force -Path $dist | Out-Null

Push-Location (Join-Path $root 'haxe')
try {
    if ($Target -in 'Windows', 'Both') {
        haxelib run lime build hl -release
        if ($LASTEXITCODE -ne 0) { throw 'HashLink build failed' }
        $bin = Join-Path $PWD 'export/hl/bin'
        foreach ($required in 'SonCin.exe', 'hlboot.dat', 'lime.hdll') {
            if (!(Test-Path -LiteralPath (Join-Path $bin $required))) { throw "Missing $required in $bin" }
        }
        Compress-Archive -Path (Join-Path $bin '*') -DestinationPath (Join-Path $dist 'SonCin-Adalar-Windows-x64.zip') -Force
    }
    if ($Target -in 'HTML5', 'Both') {
        haxelib run lime build html5 -release
        if ($LASTEXITCODE -ne 0) { throw 'HTML5 build failed' }
        $bin = Join-Path $PWD 'export/html5/bin'
        Compress-Archive -Path (Join-Path $bin '*') -DestinationPath (Join-Path $dist 'SonCin-Adalar-HTML5.zip') -Force
    }
} finally {
    Pop-Location
}
