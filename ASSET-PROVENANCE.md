# Son Cin asset provenance

The original Varta Son Cin material came from the [Internet Archive item
`varta-son-cin`](https://archive.org/details/varta-son-cin). These files are
inputs to the Haxe/OpenFL port and references for the original Director behavior.

- [Director casts](source-assets/director-casts/): the complete
  `Son Cin - Exported with DirectorCastRipper` export from the decompiled Director files,
  including PNGs, WAVs, Lingo scripts, text, and
  CSV metadata. Personal absolute paths in the CSVs were replaced with relative
  paths; the other exported content is unchanged.
- [Application icon](source-assets/sc.ico): `sc.ico` from
  `Son Cin v100 - Decompiled Director Files`. Asset preparation converts it to
  `haxe/assets/icon.png` for the HTML5 favicon and native executable icon.
- [Original music WAVs](source-assets/music/): `18.wav` and
  `level1.wav` through `level7.wav` from `Son Cin v100 - Decompiled Director Files`. The
  build prepares Ogg Vorbis for native and MP3 for HTML5 from these WAVs.
- [Processed cutscenes](source-assets/video/): `mmjen`, `mavijen`, `jen`,
  `dus`, and `win01` through `win07`. The original QuickTime MOVs were
  processed with MPEG Streamclip 1.2 on Windows XP with QuickTime 7 installed
  to produce the lossless MKV intermediates. FFmpeg then encoded the MP4s with
  H.264 Main (800×450, square pixels, 25 fps constant frame rate, yuv420p,
  medium preset, CRF 23) and AAC (96 kb/s, 44.1 kHz), with MP4 faststart enabled.

The original Director project files, game executables, MOVs, and intermediate
MKVs are not included. The port builds from the checked-in inputs above.
