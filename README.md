# Son Cin — Haxe/OpenFL campaign playtest

Play all seven districts: Adalar, Sarayburnu, Surlar, Galata, Çamlıca, Levent, and Taksim. Each district has its own music and victory cutscene. Profiles from the Adalar playtest carry over: if you already cleared Adalar, **Oyna** starts Sarayburnu. **Yeni Oyun** resets the current profile's campaign to Adalar.

## Play

- **Windows x64:** Extract `dist/SonCin-Windows-x64.zip` and double-click `SonCin.exe` in the extracted folder. Keep the entire folder together. If you launch from PowerShell or create a shortcut, set the working directory to the folder containing `SonCin.exe` and `hlboot.dat`.
- **Windows x64 (hxcpp):** Extract `dist/SonCin-Windows-x64-hxcpp.zip` and run `SonCin.exe` from that folder. This build uses the native C++ target.
- **Browser:** Serve the contents of `dist/SonCin-HTML5.zip` over HTTP, open `index.html` through that server, and click **Başlat**.
- Click or press **Esc** or **Enter** to skip the intro. Choose **Jenerik** in the main menu to replay it.
- Select **Başlat**, then **Oyna** (or press Enter twice from the main menu).
- Release **↑**, **←**, or **↓** to jump. Adalar's lit arrows show which moves are legal; the animation also determines when a move is accepted. **Space** uses a shield, **P** pauses, **S** toggles music, and **Esc** opens the exit prompt. **F3** shows the Director Score frame, cel, post, and input state for side-by-side comparisons.
- **Uzman** carries remaining lives into the next district. From Galata onward, the laugh toggle skips the fall cutscene for 3,000 points at the start of that district. Finish Taksim with a qualifying total to enter the top ten.
- Double-click a player's name in the profile list to rename it. Saves are separate from LÖVE: the native build uses `menu-players.tsv` under Lime's per-user application storage directory in `soncin-haxe/`; the HTML5 build uses local storage on its current origin.

## Build

Use Haxe **4.3.7**, OpenFL **9.6.0**, Lime **8.4.0** (including HashLink **1.16.0**), Node.js and FFmpeg. The rules tests use utest **1.13.2**. From PowerShell at the repository root:

```powershell
haxelib install lime 8.4.0
haxelib install openfl 9.6.0
haxelib install utest 1.13.2
npm ci --prefix tools/matte-baker
.\tools\prepare-haxe-assets.ps1
.\tools\test-haxe.ps1
.\tools\package-haxe.ps1
```

The default packaging command produces the HashLink and HTML5 builds. For the separate hxcpp package, install hxcpp and Visual Studio's **Desktop development with C++** workload, then run `.\tools\package-haxe.ps1 -Target WindowsHxcpp`.

Asset preparation reads the checked-in Director exports and original audio from `source-assets/`. See [asset provenance](ASSET-PROVENANCE.md) for their origin. `-SourceDir` can point to an alternate directory with the same layout. The script bakes sprite transparency and converts original music to Ogg Vorbis for native and MP3 for HTML5. It only writes to `haxe/assets/`.

The build copies eleven pre-encoded cutscenes from `source-assets/video/` to `assets/video/` as loose MP4s, so the browser loads each clip when it starts.

The course tests read the original Lingo exports from `source-assets/`.

The Windows executable is also available directly in `haxe/export/hl/bin/`. For a local browser build:

```powershell
npx --yes http-server@14.1.1 haxe/export/html5/bin -a 127.0.0.1 -p 8085
```

Open `http://127.0.0.1:8085/`. The bundled Atkinson Hyperlegible font is licensed under the [SIL Open Font License](tools/fonts/OFL.txt).

### Campaign test driver

After running asset preparation, run one of the native targets:

```powershell
.\tools\test-native-campaign.ps1
.\tools\test-native-campaign.ps1 -Backend Hxcpp
```

For HTML5, run `.\tools\test-html5-campaign.ps1`, open `http://127.0.0.1:8087/`, then press **Enter** or click **Başlat**. The initial gesture lets the browser play media; the driver takes over from there. Keep the test tab visible so the browser doesn't throttle it. The page shows the result in `#campaign-smoke-status` (`data-result="pass"` or `"fail"`). Press Ctrl+C in the terminal to stop the test server.

The same driver plays the full campaign through OpenFL key-release events. It checks the intro and victory clips, a fall with exit-prompt pause/resume, the Surlar news screen, and a saved top-ten entry. Cutscenes run at 4× speed with the real decoder; allow several minutes for the full run. Native logs and isolated saves are under `haxe/export/native-campaign-smoke/`. The browser build is under `haxe/export/html5-campaign-smoke/` and uses a fresh local storage namespace for each run.
