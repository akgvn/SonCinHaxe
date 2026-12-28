param(
    [string]$SourceDir = (Join-Path (Split-Path -Parent $PSScriptRoot) 'source-assets')
)

$ErrorActionPreference = 'Stop'
$source = (Resolve-Path -LiteralPath $SourceDir).Path
$cast = Join-Path $source 'director-casts'
$media = Join-Path $source 'music'
$assets = Join-Path (Split-Path -Parent $PSScriptRoot) 'haxe/assets'
$audio = Join-Path $assets 'audio'
$fonts = Join-Path $assets 'fonts'

& haxe -cp $PSScriptRoot -lib format:3.8.0 --run BakeMatte $cast (Join-Path $assets 'casts')
if ($LASTEXITCODE -ne 0) { throw 'Cast preparation failed. See the Haxe output above.' }

New-Item -ItemType Directory -Force -Path $audio, $fonts | Out-Null
& haxe -cp $PSScriptRoot -lib format:3.8.0 --run ExtractIcon (Join-Path $source 'sc.ico') (Join-Path $assets 'icon.png')
if ($LASTEXITCODE -ne 0) { throw 'Icon conversion failed: sc.ico' }

$cues = @{zip4 = 62; nokey = 63; zip2 = 65; hey = 66; kalkanses = 71; teneke = 72}
foreach ($cue in $cues.Keys) {
    Copy-Item -LiteralPath (Join-Path $cast "levshr/$($cues[$cue]).wav") -Destination (Join-Path $audio "$cue.wav")
}
$tracks = @('18') + @(1..7 | ForEach-Object { "level$_" })
foreach ($track in $tracks) {
    $inputFile = Join-Path $media "$track.wav"
    & ffmpeg -hide_banner -loglevel error -y -i $inputFile -c:a libmp3lame -q:a 4 (Join-Path $audio "$track.mp3")
    if ($LASTEXITCODE -ne 0) { throw "MP3 conversion failed: $inputFile" }
    & ffmpeg -hide_banner -loglevel error -y -i $inputFile -c:a libvorbis -q:a 4 (Join-Path $audio "$track.ogg")
    if ($LASTEXITCODE -ne 0) { throw "Vorbis conversion failed: $inputFile" }
}

foreach ($name in 'AtkinsonHyperlegible-Regular.ttf', 'OFL.txt') {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot "fonts/$name") -Destination $fonts
}
