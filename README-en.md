# Son Cin

[Türkçe](README.md)

Son Cin is a Haxe/OpenFL port of [Varta Son Cin](https://archive.org/details/varta-son-cin), a Turkish platform game originally made in Macromedia Director. The port runs on Windows x64 and in modern web browsers without Director or QuickTime.

Jump from post to post across seven districts of Istanbul: Adalar, Sarayburnu, Surlar, Galata, Çamlıca, Levent, and Taksim. The port includes the original Turkish menus, district layouts, music and cutscenes, plus both difficulty modes, saved player profiles, and the campaign top ten.

## Playing

Choose **Başlat**, then **Oyna** to start or continue a campaign. Choose **Yeni Oyun** to reset the current profile’s campaign, or **Jenerik** to replay the intro.

| Control | Action |
| --- | --- |
| ↑, ←, ↓ | Jump on key release. The animation determines when a move is accepted; Adalar’s lit arrows show which moves are legal. |
| Space | Use a shield. |
| P | Pause. |
| S | Toggle music. |
| Esc | Open the exit prompt. |

Click or press **Esc** or **Enter** to skip the intro. In **Uzman** mode, remaining lives carry into the next district. Finish Taksim with a qualifying total to enter the top ten.

## Build and run

The checkout contains the assets needed to build the port. On Windows, install [Haxe](https://haxe.org/download/) **4.3.7** and FFmpeg, then run these commands from the repository root in PowerShell:

```powershell
haxelib install lime 8.4.0
haxelib install openfl 9.6.0
haxelib install format 3.8.0
.\tools\prepare-haxe-assets.ps1
.\tools\package-haxe.ps1
```

Packaging creates these archives in `dist/`:

- **Windows x64 — `SonCin-Windows-x64.zip`:** Extract the whole archive and run `SonCin.exe` from the extracted folder. This build uses HashLink **1.16.0**, bundled with Lime.
- **HTML5 — `SonCin-HTML5.zip`:** Extract the archive and serve its contents over HTTP. Open the page and click **Başlat** to enable audio and video. You can also serve the unpackaged build directly from `haxe/export/html5/bin/`.

For a Windows C++ build, install hxcpp (`haxelib install hxcpp`) and Visual Studio’s **Desktop development with C++** workload. Run `.\tools\package-haxe.ps1 -Target WindowsHxcpp` to create `dist/SonCin-Windows-x64-hxcpp.zip`.

## Source and assets

- [`haxe/src/game/`](haxe/src/game/) contains the platform-independent game rules, district layouts, and menu and profile models. [`haxe/src/Main.hx`](haxe/src/Main.hx) ties these together with the OpenFL views, media, and storage.
- [`source-assets/`](source-assets/) contains the Director cast exports (including Lingo), original music WAVs, and 11 MP4 cutscenes. Asset preparation processes the sprites and music; the builds copy the MP4s as separate files. See [asset provenance](ASSET-PROVENANCE.md) for the source and conversion history.
- The bundled Atkinson Hyperlegible font is licensed under the [SIL Open Font License](tools/fonts/OFL.txt).

## Testing

Install utest with `haxelib install utest 1.13.2`, then run `.\tools\test-haxe.ps1`. The tests cover gameplay and profile rules and compare all seven district layouts with the original Lingo exports. In-game, **F3** shows the Director Score frame, cel, post, and input state for side-by-side comparison with the original.

The [campaign smoke test](haxe/tests/integration/CampaignSmoke.hx) plays through the campaign with real cutscenes and isolated saves. After preparing assets, run `.\tools\test-native-campaign.ps1` for HashLink or add `-Backend Hxcpp`.

For HTML5, install the Haxe libraries used by Lime's local server:

```powershell
haxelib install hxp 1.3.2
haxelib install crossbyte 1.2.0
.\tools\test-html5-campaign.ps1
```

Open `http://127.0.0.1:8087/` and press **Enter** or click **Başlat** once to enable playback. Keep the tab visible until the page reports `pass` or `fail`. Use `-Port` to select a different port, and press Ctrl+C in the terminal to stop the server.
