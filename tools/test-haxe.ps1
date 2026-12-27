$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    haxe -cp haxe/src -cp haxe/tests -lib utest:1.13.2 --run TestMain
    if ($LASTEXITCODE -ne 0) { throw "Haxe tests failed ($LASTEXITCODE)" }
} finally {
    Pop-Location
}
